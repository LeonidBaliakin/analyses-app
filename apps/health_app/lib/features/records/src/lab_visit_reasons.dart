import 'package:document_processing/document_processing.dart';
import 'package:flutter/foundation.dart';

class LabVisitReasons extends ChangeNotifier {
  LabVisitReasons(this.repository, this.profileId);

  static const prefix = 'lab-visit:';
  final UploadContextRepository? repository;
  final String profileId;
  Map<String, String> reasons = const {};
  List<String> custom = const [];
  bool failed = false;
  bool _disposed = false;

  Future<void> load() async {
    final storage = repository;
    if (storage == null) return;
    try {
      final drafts = await storage.uploadContexts(profileId);
      final choices = await storage.visitReasons(profileId);
      reasons = {
        for (final draft in drafts)
          if (draft.id.startsWith(prefix) &&
              draft[UploadContextField.reason].isNotEmpty)
            draft.id.substring(prefix.length): draft[UploadContextField.reason],
      };
      custom = choices;
      failed = false;
    } catch (_) {
      failed = true;
    }
    if (!_disposed) notifyListeners();
  }

  Future<bool> choose(String id, String value) async {
    final storage = repository;
    if (storage == null) return false;
    final key = '$prefix$id';
    try {
      final draft =
          await storage.readUploadContext(profileId, key) ??
          UploadContextDraft(id: key, profileId: profileId, selectionId: key);
      await storage.saveUploadContext(
        draft.copyWith(values: {UploadContextField.reason: value}),
        draft.revision,
      );
      await load();
      return true;
    } catch (_) {
      failed = true;
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  Future<bool> remember(String value) async {
    if (value.trim().isEmpty ||
        value.trim().length > 200 ||
        repository == null) {
      return false;
    }
    try {
      await repository!.addVisitReason(profileId, value);
      await load();
      return true;
    } catch (_) {
      failed = true;
      if (!_disposed) notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
