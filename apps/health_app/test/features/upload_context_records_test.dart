import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:design_system/design_system.dart';
import 'package:document_processing/document_processing.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/records/records.dart';
import 'package:health_app/features/records/src/upload_context_list.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:local_store/local_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

/// Faults cross the real SQLite transaction boundary; no fake persistence masks
/// whether records, outbox and confirmation status actually committed.
class ContextFaultRepository
    implements HealthRecordBatchRepository, UploadContextRepository {
  ContextFaultRepository(this.database);
  final RecordsDatabase database;
  bool failBefore = false, loseReply = false;
  final calls = <List<RecordMutation>>[];

  @override
  Future<List<RecordEntry>> read(String profileId) => database.read(profileId);
  @override
  Future<List<RecordEntry>> history(String profileId, String recordId) =>
      database.history(profileId, recordId);
  @override
  Future<int> commit(RecordMutation mutation) => database.commit(mutation);
  @override
  Future<List<int>> commitBatch(List<RecordMutation> mutations) =>
      database.commitBatch(mutations);

  // The fixture owns the executor lifetime, including a deliberate reopen.
  @override
  Future<void> close() async {}

  @override
  Future<UploadContextDraft?> readUploadContext(String profileId, String id) =>
      database.readUploadContext(profileId, id);
  @override
  Future<List<UploadContextDraft>> uploadContexts(String profileId) =>
      database.uploadContexts(profileId);
  @override
  Future<UploadContextDraft> saveUploadContext(
    UploadContextDraft draft,
    int expectedRevision,
  ) => database.saveUploadContext(draft, expectedRevision);
  @override
  Future<List<String>> visitReasons(String profileId) =>
      database.visitReasons(profileId);
  @override
  Future<void> addVisitReason(String profileId, String reason) =>
      database.addVisitReason(profileId, reason);

  @override
  Future<UploadContextDraft> confirmUploadContext(
    UploadContextDraft draft,
    int expectedRevision,
    List<RecordMutation> mutations,
  ) async {
    calls.add(mutations);
    if (failBefore) {
      failBefore = false;
      throw StateError('synthetic precommit failure');
    }
    final result = await database.confirmUploadContext(
      draft,
      expectedRevision,
      mutations,
    );
    if (loseReply) {
      loseReply = false;
      throw StateError('synthetic lost success response');
    }
    return result;
  }
}

const profile = MedicalProfile(
  id: RecordsViewModel.profileId,
  name: 'Synthetic person',
);
Future<RecordsViewModel> modelFor(
  HealthRecordsRepository db, {
  bool seed = true,
}) async {
  if (seed) {
    await db.commit(
      const RecordMutation(
        operationId: 'profile',
        record: profile,
        expectedRevision: 0,
      ),
    );
  }
  final model = RecordsViewModel(
    repository: db,
    newId: () => 'synthetic-id',
    clock: () => DateTime(2026, 11, 28),
  );
  await model.load();
  return model;
}

Future<UploadContextDraft> saveContext(
  UploadContextRepository repo, {
  String id = 'context',
}) => repo.saveUploadContext(
  UploadContextDraft(
    id: id,
    profileId: RecordsViewModel.profileId,
    selectionId: 'original-$id',
    confirmationOperationId: 'confirm-$id',
    values: {
      UploadContextField.reason: 'Synthetic new reason',
      UploadContextField.sampleDate: '2026-11-28',
      UploadContextField.hadIllness: 'yes',
      UploadContextField.illnessName: 'Synthetic illness',
      UploadContextField.weight: '82,00',
    },
  ),
  0,
);
Future<int> outboxCount(RecordsDatabase db) async =>
    (await db.customSelect('SELECT * FROM outbox').get()).length;

void main() {
  test('lost confirmation response, refresh and restart do not create a second medical batch', () async {
    final temp = Directory.systemTemp.createTempSync('upload-context-vm-'),
        file = File('${temp.path}/records.sqlite');
    final db = RecordsDatabase(NativeDatabase(file)),
        repository = ContextFaultRepository(db),
        model = await modelFor(repository),
        draft = await saveContext(db);
    repository.loseReply = true;
    expect(
      await model.confirmUploadContext(draft, draft.confirmationOperationId),
      isFalse,
    );
    expect(await outboxCount(db), 3);
    expect(
      (await db.readUploadContext(
        RecordsViewModel.profileId,
        draft.id,
      ))!.confirmed,
      isTrue,
    );
    await model.load();
    expect(
      await model.confirmUploadContext(draft, draft.confirmationOperationId),
      isTrue,
    );
    expect(repository.calls, hasLength(1));
    expect(await outboxCount(db), 3);
    await db.close();
    model.dispose();
    final reopened = RecordsDatabase(NativeDatabase(file)),
        reopenedRepository = ContextFaultRepository(reopened),
        second = await modelFor(reopenedRepository, seed: false);
    expect(
      await second.confirmUploadContext(draft, draft.confirmationOperationId),
      isTrue,
    );
    expect(reopenedRepository.calls, isEmpty);
    expect(await outboxCount(reopened), 3);
    expect(second.ofKind(RecordKind.measurement), hasLength(1));
    expect(
      (second.profile!.record as MedicalProfile).details!.events,
      hasLength(1),
    );
    final altered = draft.copyWith(
      values: {...draft.values, UploadContextField.weight: '90'},
    );
    expect(
      await second.confirmUploadContext(altered, draft.confirmationOperationId),
      isFalse,
    );
    expect(second.error, RecordsError.invalid);
    expect(await outboxCount(reopened), 3);
    await reopened.close();
    second.dispose();
    temp.deleteSync(recursive: true);
  });
  test(
    'retry uses the immutable first batch and cannot overwrite a newer profile',
    () async {
      final db = RecordsDatabase(NativeDatabase.memory()),
          repository = ContextFaultRepository(db),
          model = await modelFor(repository),
          draft = await saveContext(db);
      repository.failBefore = true;
      expect(
        await model.confirmUploadContext(draft, draft.confirmationOperationId),
        isFalse,
      );
      await db.commit(
        RecordMutation(
          operationId: 'external-edit',
          record: profile.copyWith(name: 'Newer source name'),
          expectedRevision: 1,
        ),
      );
      await model.load();
      expect(
        await model.confirmUploadContext(draft, draft.confirmationOperationId),
        isFalse,
      );
      expect(model.error, RecordsError.conflict);
      expect(identical(repository.calls[0], repository.calls[1]), isTrue);
      expect(
        () => repository.calls.first.add(repository.calls.first.first),
        throwsUnsupportedError,
      );
      expect(
        (model.profile!.record as MedicalProfile).name,
        'Newer source name',
      );
      expect(model.ofKind(RecordKind.measurement), isEmpty);
      expect(
        (await db.readUploadContext(
          RecordsViewModel.profileId,
          draft.id,
        ))!.confirmed,
        isFalse,
      );
      expect(await outboxCount(db), 2);
      await db.close();
      model.dispose();
    },
  );
  testWidgets(
    'a live upload context list refreshes after context-only saves and confirmation',
    (tester) async {
      final db = RecordsDatabase(NativeDatabase.memory()),
          model = await modelFor(ContextFaultRepository(db));
      addTearDown(() async {
        await db.close();
        model.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.light,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: LocalUploadContexts(model: model),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Synthetic new reason'), findsNothing);
      final draft = (await tester.runAsync(() => saveContext(db)))!;
      model.notifyUploadContextsChanged();
      await tester.pumpAndSettle();
      expect(find.text('Synthetic new reason'), findsOneWidget);
      final before = model.uploadContextsRevision;
      expect(
        await tester.runAsync(
          () =>
              model.confirmUploadContext(draft, draft.confirmationOperationId),
        ),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(model.uploadContextsRevision, greaterThan(before));
      expect(
        find.textContaining('Context confirmed on this device.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
