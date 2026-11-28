import 'package:document_processing/document_processing.dart';
import 'package:medical_domain/medical_domain.dart';

/// Session-only synthetic drafts. Never writes medical records or an outbox.
final class DemoUploadContextRepository implements UploadContextRepository {
  final _drafts = <String, UploadContextDraft>{};
  final _reasons = <String, List<String>>{};
  String _key(String profile, String id) => '$profile/$id';
  @override
  Future<UploadContextDraft?> readUploadContext(
    String profileId,
    String id,
  ) async => _drafts[_key(profileId, id)];
  @override
  Future<List<UploadContextDraft>> uploadContexts(String profileId) async =>
      _drafts.values.where((d) => d.profileId == profileId).toList();
  @override
  Future<UploadContextDraft> saveUploadContext(
    UploadContextDraft d,
    int expectedRevision,
  ) async {
    d.validate();
    final key = _key(d.profileId, d.id), old = _drafts[key];
    if ((old?.revision ?? 0) != expectedRevision || old?.confirmed == true) {
      throw const RecordConflict();
    }
    return _drafts[key] = d.copyWith(revision: expectedRevision + 1);
  }

  @override
  Future<UploadContextDraft> confirmUploadContext(
    UploadContextDraft d,
    int revision,
    List<RecordMutation> mutations,
  ) async => throw UnsupportedError('Synthetic draft cannot confirm records');
  @override
  Future<List<String>> visitReasons(String profileId) async =>
      List.unmodifiable(_reasons[profileId] ?? []);
  @override
  Future<void> addVisitReason(String profileId, String reason) async {
    final list = _reasons.putIfAbsent(profileId, () => []);
    if (!list.contains(reason)) list.insert(0, reason);
  }
}
