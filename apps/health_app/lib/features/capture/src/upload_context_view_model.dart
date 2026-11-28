import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:document_processing/document_processing.dart';
import 'package:medical_domain/medical_domain.dart';

final class UploadContextViewModel extends ChangeNotifier {
  UploadContextViewModel({
    required UploadContextDraft draft,
    required this.newId,
    this.repository,
    this.confirm,
    this.courses = const [],
    this.isDemo = false,
    // Keep the public draft: argument while the mutable snapshot stays private.
    // ignore: prefer_initializing_formals
  }) : _draft = draft;
  UploadContextDraft _draft;
  UploadContextDraft get draft => _draft;
  final UploadContextRepository? repository;
  final String Function() newId;
  final Future<bool> Function(UploadContextDraft, String)? confirm;
  final List<MedicationCourse> courses;
  final bool isDemo;
  List<String> customReasons = const [];
  bool loading = false,
      saving = false,
      confirming = false,
      saveFailed = false,
      invalid = false,
      confirmFailed = false,
      _disposed = false;
  String? _saved;
  Future<void> _pending = Future.value();
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  String _fingerprint(UploadContextDraft d) =>
      jsonEncode(encodeUploadContext(d.copyWith(revision: 0)));
  Future<void> load() async {
    loading = true;
    _notify();
    try {
      final saved = await repository?.readUploadContext(
        _draft.profileId,
        _draft.id,
      );
      if (saved != null) _draft = saved;
      customReasons = await repository?.visitReasons(_draft.profileId) ?? [];
      _saved = saved == null ? null : _fingerprint(saved);
      saveFailed = false;
    } catch (_) {
      saveFailed = true;
    } finally {
      loading = false;
      _notify();
    }
  }

  void set(UploadContextField field, String value) {
    if (confirming || _draft.confirmed) return;
    _draft = _draft.copyWith(
      values: {..._draft.values, field: value},
      confirmationOperationId: '',
    );
    invalid = false;
    confirmFailed = false;
    _notify();
    saveDraft();
  }

  void selectMedication(String id, bool selected) {
    if (confirming || _draft.confirmed) return;
    final ids = {..._draft.selectedMedicationIds};
    selected ? ids.add(id) : ids.remove(id);
    _draft = _draft.copyWith(
      selectedMedicationIds: ids,
      confirmationOperationId: '',
    );
    _notify();
    saveDraft();
  }

  Future<bool> saveDraft() async {
    var ok = false;
    _pending = _pending.then((_) async {
      ok = await _write();
    });
    await _pending;
    return ok;
  }

  Future<bool> _write() async {
    final target = _draft;
    if (_saved == _fingerprint(target)) return true;
    if (repository == null) {
      saveFailed = true;
      _notify();
      return false;
    }
    saving = true;
    _notify();
    try {
      final saved = await repository!.saveUploadContext(
        target,
        target.revision,
      );
      _draft = _draft.copyWith(revision: saved.revision);
      _saved = _fingerprint(saved);
      saveFailed = false;
      return true;
    } catch (_) {
      saveFailed = true;
      return false;
    } finally {
      saving = false;
      _notify();
    }
  }

  Future<bool> addReason(String value) async {
    final text = value.trim();
    if (text.isEmpty || text.length > 200) {
      invalid = true;
      _notify();
      return false;
    }
    if (!customReasons.contains(text)) customReasons = [text, ...customReasons];
    set(UploadContextField.reason, text);
    if (repository == null) {
      saveFailed = true;
      _notify();
      return false;
    }
    try {
      await repository!.addVisitReason(_draft.profileId, text);
      saveFailed = false;
      _notify();
      return true;
    } catch (_) {
      saveFailed = true;
      _notify();
      return false;
    }
  }

  Future<bool> confirmContext() async {
    if (confirming || loading || _draft.confirmed) return _draft.confirmed;
    confirming = true;
    invalid = false;
    confirmFailed = false;
    _notify();
    try {
      _draft.validate(confirmation: true);
      if (confirm == null) {
        confirmFailed = true;
        return false;
      }
      if (_draft.confirmationOperationId.isEmpty) {
        _draft = _draft.copyWith(confirmationOperationId: newId());
      }
      if (!await saveDraft()) return false;
      if (!await confirm!(_draft, _draft.confirmationOperationId)) {
        confirmFailed = true;
        return false;
      }
      final stored = await repository?.readUploadContext(
        _draft.profileId,
        _draft.id,
      );
      _draft = stored ?? _draft.copyWith(confirmed: true);
      _saved = _fingerprint(_draft);
      return true;
    } on InvalidRecord {
      invalid = true;
      return false;
    } on FormatException {
      invalid = true;
      return false;
    } catch (_) {
      confirmFailed = true;
      return false;
    } finally {
      confirming = false;
      _notify();
    }
  }

  Future<void> get settled => _pending;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
