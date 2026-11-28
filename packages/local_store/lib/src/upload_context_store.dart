import 'dart:convert';

import 'package:document_processing/document_processing.dart';
import 'package:drift/drift.dart';
import 'package:medical_domain/medical_domain.dart';

import 'record_codec.dart';

mixin UploadContextStorage on GeneratedDatabase
    implements UploadContextRepository {
  static const schema = [
    '''CREATE TABLE upload_context_drafts (profile_id TEXT NOT NULL,id TEXT NOT NULL,selection_id TEXT NOT NULL,revision INTEGER NOT NULL,payload TEXT NOT NULL,confirmation_request TEXT,PRIMARY KEY(profile_id,id))''',
    '''CREATE TABLE visit_reason_choices (profile_id TEXT NOT NULL,reason TEXT NOT NULL,PRIMARY KEY(profile_id,reason))''',
  ];
  @override
  Future<UploadContextDraft?> readUploadContext(
    String profileId,
    String id,
  ) async {
    final row = await customSelect(
      'SELECT payload FROM upload_context_drafts WHERE profile_id=? AND id=?',
      variables: [Variable(profileId), Variable(id)],
    ).getSingleOrNull();
    return row == null
        ? null
        : decodeUploadContext(
            jsonDecode(row.read<String>('payload')) as Map<String, dynamic>,
          );
  }

  @override
  Future<List<UploadContextDraft>> uploadContexts(String profileId) async =>
      (await customSelect(
            'SELECT payload FROM upload_context_drafts WHERE profile_id=? ORDER BY id',
            variables: [Variable(profileId)],
          ).get())
          .map(
            (r) => decodeUploadContext(
              jsonDecode(r.read<String>('payload')) as Map<String, dynamic>,
            ),
          )
          .toList();
  @override
  Future<UploadContextDraft> saveUploadContext(
    UploadContextDraft draft,
    int expectedRevision,
  ) => transaction(() async {
    draft.validate();
    final old = await readUploadContext(draft.profileId, draft.id);
    if (old?.confirmed == true) throw const RecordConflict();
    if (old != null && old.selectionId != draft.selectionId) {
      throw const OperationMismatch();
    }
    if (old != null &&
        old.revision == expectedRevision + 1 &&
        jsonEncode(encodeUploadContext(old)) ==
            jsonEncode(
              encodeUploadContext(draft.copyWith(revision: old.revision)),
            )) {
      return old;
    }
    if ((old?.revision ?? 0) != expectedRevision) throw const RecordConflict();
    final next = draft.copyWith(
      revision: expectedRevision + 1,
      confirmed: false,
    );
    await customStatement(
      'INSERT INTO upload_context_drafts(profile_id,id,selection_id,revision,payload) VALUES(?,?,?,?,?) ON CONFLICT(profile_id,id) DO UPDATE SET revision=excluded.revision,payload=excluded.payload',
      [
        next.profileId,
        next.id,
        next.selectionId,
        next.revision,
        jsonEncode(encodeUploadContext(next)),
      ],
    );
    return next;
  });
  @override
  Future<UploadContextDraft> confirmUploadContext(
    UploadContextDraft draft,
    int expectedRevision,
    List<RecordMutation> mutations,
  ) => transaction(() async {
    draft.validate(confirmation: true);
    if (draft.confirmationOperationId.isEmpty) {
      throw const InvalidRecord('operation');
    }
    if (mutations.any(
      (m) =>
          m.record.profileId != draft.profileId ||
          !m.operationId.startsWith('${draft.confirmationOperationId}:'),
    )) {
      throw const InvalidRecord('operation');
    }
    final request = jsonEncode({
      'draft': encodeUploadContext(draft),
      'expectedRevision': expectedRevision,
      'mutations': [
        for (final m in mutations)
          {
            'operation': m.operationId,
            'revision': m.expectedRevision,
            'delete': m.delete,
            'record': encodeRecord(m.record),
          },
      ],
    });
    final row = await customSelect(
      'SELECT payload,confirmation_request FROM upload_context_drafts WHERE profile_id=? AND id=?',
      variables: [Variable(draft.profileId), Variable(draft.id)],
    ).getSingleOrNull();
    if (row == null) throw const RecordConflict();
    final old = decodeUploadContext(
      jsonDecode(row.read<String>('payload')) as Map<String, dynamic>,
    );
    if (old.confirmed) {
      if (row.readNullable<String>('confirmation_request') != request) {
        throw const OperationMismatch();
      }
      return old;
    }
    if (old.revision != expectedRevision ||
        jsonEncode(encodeUploadContext(old)) !=
            jsonEncode(encodeUploadContext(draft))) {
      throw const RecordConflict();
    }
    if (mutations.isNotEmpty) {
      await (this as HealthRecordBatchRepository).commitBatch(mutations);
    }
    final next = draft.copyWith(
      revision: expectedRevision + 1,
      confirmed: true,
    );
    await customStatement(
      'UPDATE upload_context_drafts SET revision=?,payload=?,confirmation_request=? WHERE profile_id=? AND id=?',
      [
        next.revision,
        jsonEncode(encodeUploadContext(next)),
        request,
        next.profileId,
        next.id,
      ],
    );
    return next;
  });
  @override
  Future<List<String>> visitReasons(String profileId) async =>
      (await customSelect(
        'SELECT reason FROM visit_reason_choices WHERE profile_id=? ORDER BY rowid DESC',
        variables: [Variable(profileId)],
      ).get()).map((r) => r.read<String>('reason')).toList();
  @override
  Future<void> addVisitReason(String profileId, String reason) async {
    final text = reason.trim();
    if (profileId.isEmpty || text.isEmpty || text.length > 200) {
      throw const InvalidRecord('reason');
    }
    await customStatement(
      'INSERT INTO visit_reason_choices(profile_id,reason) VALUES(?,?) ON CONFLICT DO NOTHING',
      [profileId, text],
    );
  }
}
