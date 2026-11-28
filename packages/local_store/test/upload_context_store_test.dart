import 'dart:convert';
import 'dart:io';

import 'package:document_processing/document_processing.dart';
import 'package:drift/native.dart';
import 'package:local_store/local_store.dart';
import 'package:medical_domain/medical_domain.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  late Directory temp;
  late File file;
  late RecordsDatabase db;
  setUp(() {
    temp = Directory.systemTemp.createTempSync('upload-context-');
    file = File('${temp.path}/records.sqlite');
    db = RecordsDatabase(NativeDatabase(file));
  });
  tearDown(() async {
    await db.close();
    temp.deleteSync(recursive: true);
  });
  const profile = MedicalProfile(id: 'p', name: 'Synthetic');
  Future<void> seed() async {
    await db.commit(
      const RecordMutation(
        operationId: 'profile',
        record: profile,
        expectedRevision: 0,
      ),
    );
  }

  test('v5 upgrade preserves medical payload/history/outbox and restores partial context and custom reason', () async {
    await seed();
    final previous =
        (await db.customSelect('SELECT payload FROM records').getSingle())
            .read<String>('payload');
    await db.close();
    final raw = sqlite3.open(file.path);
    raw.execute('DROP TABLE upload_context_drafts');
    raw.execute('DROP TABLE visit_reason_choices');
    raw.execute('PRAGMA user_version=5');
    raw.close();
    db = RecordsDatabase(NativeDatabase(file));
    expect((await db.read('p')).single.record.id, 'p');
    final draft = UploadContextDraft(
      id: 'draft',
      profileId: 'p',
      selectionId: 'original-1',
      values: {
        UploadContextField.sampleDate: '2026-',
        UploadContextField.illnessStart: '2026-11-',
        UploadContextField.reason: 'Санаторий «Сосны», март',
        UploadContextField.weight: '82,00',
        UploadContextField.note: 'Original patient context',
      },
    );
    final saved = await db.saveUploadContext(draft, 0);
    await db.addVisitReason('p', 'Санаторий «Сосны», март');
    expect(saved.revision, 1);
    await db.close();
    db = RecordsDatabase(NativeDatabase(file));
    final restored = (await db.readUploadContext('p', 'draft'))!;
    expect(restored[UploadContextField.sampleDate], '2026-');
    expect(restored[UploadContextField.illnessStart], '2026-11-');
    expect(restored[UploadContextField.weight], '82,00');
    expect(await db.visitReasons('p'), ['Санаторий «Сосны», март']);
    expect(
      (await db.customSelect('SELECT payload FROM records').getSingle())
          .read<String>('payload'),
      previous,
    );
    expect(await db.history('p', 'p'), hasLength(1));
    expect(await db.customSelect('SELECT * FROM outbox').get(), hasLength(1));
    expect(
      () => confirmedUploadContextRecords(restored, profile, []),
      throwsA(anything),
    );
  });
  test('context confirmation rolls back events and status on outbox failure, then replays once after restart', () async {
    await seed();
    final saved = await db.saveUploadContext(
      UploadContextDraft(
        id: 'd',
        profileId: 'p',
        selectionId: 'original-1',
        confirmationOperationId: 'confirm-1',
        values: {
          UploadContextField.sampleDate: '2026-11-28',
          UploadContextField.weight: '82,00',
          UploadContextField.hadIllness: 'yes',
          UploadContextField.illnessName: 'Synthetic illness',
        },
      ),
      0,
    );
    final records = confirmedUploadContextRecords(saved, profile, []);
    final mutations = [
      for (final r in records)
        RecordMutation(
          operationId: 'confirm-1:${r.id}',
          record: r,
          expectedRevision: r is MedicalProfile ? 1 : 0,
        ),
    ];
    await db.customStatement(
      "CREATE TRIGGER context_outbox_failure BEFORE INSERT ON outbox WHEN NEW.operation_id='confirm-1:upload-d-weight' BEGIN SELECT RAISE(ABORT,'synthetic fault'); END",
    );
    await expectLater(
      db.confirmUploadContext(saved, saved.revision, mutations),
      throwsA(anything),
    );
    expect((await db.readUploadContext('p', 'd'))!.confirmed, isFalse);
    expect(await db.read('p'), hasLength(1));
    expect(await db.customSelect('SELECT * FROM outbox').get(), hasLength(1));
    await db.customStatement('DROP TRIGGER context_outbox_failure');
    final confirmed = await db.confirmUploadContext(
      saved,
      saved.revision,
      mutations,
    );
    expect(confirmed.confirmed, isTrue);
    final illness =
        ((await db.read('p'))
                    .firstWhere((r) => r.record is MedicalProfile)
                    .record
                as MedicalProfile)
            .details!
            .events
            .single;
    expect(illness.start, isNull);
    expect(illness.end, isNull);
    await db.close();
    db = RecordsDatabase(NativeDatabase(file));
    expect(
      (await db.confirmUploadContext(
        saved,
        saved.revision,
        mutations,
      )).confirmed,
      isTrue,
    );
    expect(await db.read('p'), hasLength(2));
    expect(await db.customSelect('SELECT * FROM outbox').get(), hasLength(3));
    expect((await db.readUploadContext('p', 'd'))!.confirmed, isTrue);
    await expectLater(
      db.confirmUploadContext(
        saved.copyWith(
          values: {...saved.values, UploadContextField.note: 'different'},
        ),
        saved.revision,
        mutations,
      ),
      throwsA(isA<OperationMismatch>()),
    );
  });
  test('stale draft changes and cross-profile confirmation cannot overwrite context', () async {
    await seed();
    final draft = UploadContextDraft(
      id: 'd',
      profileId: 'p',
      selectionId: 'o',
      confirmationOperationId: 'op',
    );
    final saved = await db.saveUploadContext(draft, 0);
    await expectLater(
      db.saveUploadContext(
        draft.copyWith(values: {UploadContextField.reason: 'changed'}),
        0,
      ),
      throwsA(isA<RecordConflict>()),
    );
    final other = HomeMeasurement(
      id: 'other',
      profileId: 'q',
      name: 'Weight',
      value: const SourceValue('80', ResultValueKind.numeric),
      date: CalendarDate(2026, 11, 28),
      unit: 'kg',
    );
    await expectLater(
      db.confirmUploadContext(saved, saved.revision, [
        RecordMutation(
          operationId: 'op:other',
          record: other,
          expectedRevision: 0,
        ),
      ]),
      throwsA(isA<InvalidRecord>()),
    );
    expect(
      jsonEncode(encodeUploadContext((await db.readUploadContext('p', 'd'))!)),
      jsonEncode(encodeUploadContext(saved)),
    );
  });
}
