import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:medical_domain/medical_domain.dart';
import 'package:document_processing/document_processing.dart';
import 'package:medical_terminology/medical_terminology.dart';

enum RecordsError { load, save, conflict, invalid }

/// UI state and commands; the repository owns durable records and transactions.
final class RecordsViewModel extends ChangeNotifier {
  RecordsViewModel({
    required HealthRecordsRepository repository,
    required this.newId,
    required this.clock,
    TerminologyCatalog? terminology,
  }) : uploadContexts = repository is UploadContextRepository
           ? repository as UploadContextRepository
           : null,
       _records = HealthRecords(repository),
       terminology = terminology ?? bundledTerminology;
  static const profileId = 'local-profile';
  final HealthRecords _records;
  final UploadContextRepository? uploadContexts;
  final Map<String, List<RecordMutation>> _uploadCommands = {};
  final Map<String, UploadContextDraft> _uploadRequests = {};
  int _uploadContextsRevision = 0;
  int get uploadContextsRevision => _uploadContextsRevision;

  /// Composition adapters call this after a contextual draft has been written.
  /// Context-only saves do not require reloading the medical record collection.
  void notifyUploadContextsChanged() {
    if (_disposed) return;
    _uploadContextsRevision++;
    _notify();
  }

  bool _sameUploadRequest(UploadContextDraft a, UploadContextDraft b) =>
      a.id == b.id &&
      a.profileId == b.profileId &&
      a.selectionId == b.selectionId &&
      a.confirmationOperationId == b.confirmationOperationId &&
      mapEquals(a.values, b.values) &&
      setEquals(a.originalMedicationIds, b.originalMedicationIds) &&
      setEquals(a.selectedMedicationIds, b.selectedMedicationIds);
  Future<bool> confirmUploadContext(
    UploadContextDraft draft,
    String operation,
  ) async {
    if (saving ||
        loading ||
        !loaded ||
        uploadContexts == null ||
        profile == null) {
      return false;
    }
    saving = true;
    error = null;
    _notify();
    try {
      if (operation.isEmpty ||
          operation != draft.confirmationOperationId ||
          draft.profileId != profileId) {
        throw const InvalidRecord('operation');
      }
      final existing = await uploadContexts!.readUploadContext(
        profileId,
        draft.id,
      );
      if (existing != null && existing.confirmed) {
        if (!_sameUploadRequest(existing, draft)) {
          throw const OperationMismatch();
        }
        _entries = List.unmodifiable(await _records.repository.read(profileId));
        _uploadContextsRevision++;
        return true;
      }
      final previous = _uploadRequests[operation];
      if (previous != null && !_sameUploadRequest(previous, draft)) {
        throw const OperationMismatch();
      }
      _uploadRequests.putIfAbsent(operation, () => draft);
      final changes = _uploadCommands.putIfAbsent(
        operation,
        () => List<RecordMutation>.unmodifiable([
          for (final record in confirmedUploadContextRecords(
            draft,
            profile!.record as MedicalProfile,
            ofKind(RecordKind.medication)
                .map((e) => e.record as MedicationCourse)
                .toList(),
          ))
            RecordMutation(
              operationId: '$operation:${record.id}',
              record: record,
              expectedRevision:
                  _entries
                      .where((e) => e.record.id == record.id)
                      .firstOrNull
                      ?.revision ??
                  0,
            ),
        ]),
      );
      await uploadContexts!.confirmUploadContext(
        draft,
        draft.revision,
        changes,
      );
      _entries = List.unmodifiable(await _records.repository.read(profileId));
      _uploadContextsRevision++;
      return true;
    } on OperationMismatch {
      error = RecordsError.invalid;
      return false;
    } on RecordConflict {
      error = RecordsError.conflict;
      return false;
    } on InvalidRecord {
      error = RecordsError.invalid;
      return false;
    } on FormatException {
      error = RecordsError.invalid;
      return false;
    } catch (_) {
      error = RecordsError.save;
      return false;
    } finally {
      saving = false;
      _notify();
    }
  }

  final TerminologyCatalog terminology;
  final String Function() newId;
  final DateTime Function() clock;
  List<RecordEntry> _entries = const [];
  List<RecordEntry> get entries => _entries;
  bool loading = false, saving = false, loaded = false, _disposed = false;
  RecordsError? error;
  RecordEntry? get profile =>
      _entries.where((e) => e.record is MedicalProfile).firstOrNull;
  List<RecordEntry> ofKind(RecordKind kind) =>
      _entries.where((e) => e.record.kind == kind).toList(growable: false);
  CalendarDate get today {
    final now = clock();
    return CalendarDate(now.year, now.month, now.day);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    if (loading || saving) return;
    loading = true;
    error = null;
    _notify();
    try {
      _entries = List.unmodifiable(await _records.repository.read(profileId));
      loaded = true;
      _uploadContextsRevision++;
    } catch (_) {
      error = RecordsError.load;
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<bool> save(RecordMutation mutation) async {
    if (saving || loading || !loaded) return false;
    saving = true;
    error = null;
    _notify();
    try {
      await _records.save(mutation);
      _entries = List.unmodifiable(await _records.repository.read(profileId));
      return true;
    } on RecordConflict {
      error = RecordsError.conflict;
      return false;
    } on InvalidRecord {
      error = RecordsError.invalid;
      return false;
    } catch (_) {
      error = RecordsError.save;
      return false;
    } finally {
      saving = false;
      _notify();
    }
  }

  Future<bool> saveBatch(List<RecordMutation> mutations) async {
    if (saving || loading || !loaded) return false;
    saving = true;
    error = null;
    _notify();
    try {
      await _records.saveBatch(mutations);
      _entries = List.unmodifiable(await _records.repository.read(profileId));
      return true;
    } on RecordConflict {
      error = RecordsError.conflict;
      return false;
    } on InvalidRecord {
      error = RecordsError.invalid;
      return false;
    } catch (_) {
      error = RecordsError.save;
      return false;
    } finally {
      saving = false;
      _notify();
    }
  }

  Future<bool> saveWithLocalOwner(
    List<RecordMutation> records, {
    required String operationId,
    required String defaultProfileName,
  }) async {
    final needsProfile = profile == null;
    final saved = await saveBatch([
      if (needsProfile)
        RecordMutation(
          operationId: '$operationId:profile',
          expectedRevision: 0,
          record: MedicalProfile(id: profileId, name: defaultProfileName),
        ),
      ...records,
    ]);
    // Another window may have created the owner while the form was open.
    if (!saved && needsProfile && error == RecordsError.conflict) {
      await load();
    }
    return saved;
  }

  Future<List<RecordEntry>> history(String id) =>
      _records.repository.history(profileId, id);

  @override
  void dispose() {
    _disposed = true;
    unawaited(_records.repository.close().catchError((Object _) {}));
    super.dispose();
  }
}
