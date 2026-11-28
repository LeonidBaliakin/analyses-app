import 'package:flutter/foundation.dart';
import 'package:document_processing/document_processing.dart';

/// The synthetic visit projection never creates medical records. Its optional
/// repository persists contextual drafts and source reason vocabulary only.
final class VisitListViewModel extends ChangeNotifier {
  VisitListViewModel(
    List<List<String>> visits, {
    this.repository,
    this.profileId = 'synthetic-preview',
  }) : reasons = [
         for (var i = 0; i < visits.length; i++)
           i < 4
               ? 'doctor'
               : i == 4
               ? 'checkup'
               : i == 5
               ? ''
               : i == 6
               ? 'routine'
               : i == 7
               ? 'hospital'
               : 'Санаторий «Белые ночи»',
       ];
  final UploadContextRepository? repository;
  final String profileId;
  final List<String> reasons;
  List<String> customReasons = const [];
  String? filter;
  bool loading = false, saveFailed = false, _disposed = false;
  Future<void> _pending = Future.value();
  Iterable<int> get visible =>
      Iterable<int>.generate(reasons.length)
          .where((i) => filter == null || reasons[i] == filter);
  Iterable<String> get usedReasons =>
      reasons.where((r) => r.isNotEmpty).toSet();
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  String _id(int index) => 'demo-visit-${reasons.length - 1 - index}';
  Future<void> load() async {
    if (repository == null) return;
    loading = true;
    _notify();
    try {
      final stored = await repository!.uploadContexts(profileId);
      for (var i = 0; i < reasons.length; i++) {
        final d = stored.where((d) => d.id == _id(i)).firstOrNull;
        if (d != null) reasons[i] = d[UploadContextField.reason];
      }
      customReasons = await repository!.visitReasons(profileId);
      saveFailed = false;
    } catch (_) {
      saveFailed = true;
    } finally {
      loading = false;
      _notify();
    }
  }

  void selectFilter(String? value) {
    filter = value;
    _notify();
  }

  Future<void> setReason(int index, String value) async {
    reasons[index] = value;
    _notify();
    if (repository == null) return;
    _pending = _pending.then((_) async {
      try {
        final old = await repository!.readUploadContext(profileId, _id(index)),
            draft =
                old ??
                UploadContextDraft(
                  id: _id(index),
                  profileId: profileId,
                  selectionId: _id(index),
                );
        await repository!.saveUploadContext(
          draft.copyWith(
            values: {...draft.values, UploadContextField.reason: value},
          ),
          draft.revision,
        );
        saveFailed = false;
      } catch (_) {
        saveFailed = true;
      }
      _notify();
    });
    await _pending;
  }

  Future<bool> addReason(String value) async {
    final text = value.trim();
    if (text.isEmpty || text.length > 200) return false;
    if (!customReasons.contains(text)) customReasons = [text, ...customReasons];
    _notify();
    if (repository == null) return true;
    try {
      await repository!.addVisitReason(profileId, text);
      saveFailed = false;
      _notify();
      return true;
    } catch (_) {
      saveFailed = true;
      _notify();
      return false;
    }
  }

  Future<void> get settled => _pending;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
