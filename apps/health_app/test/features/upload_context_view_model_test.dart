import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/capture/capture.dart';
import 'package:medical_domain/medical_domain.dart';

class MemoryContexts implements UploadContextRepository {
  final Map<String, UploadContextDraft> drafts = {};
  final List<String> reasons = [];
  bool failSave = false;
  @override
  Future<UploadContextDraft?> readUploadContext(String p, String id) async =>
      drafts['$p:$id'];
  @override
  Future<List<UploadContextDraft>> uploadContexts(String p) async =>
      drafts.values.where((d) => d.profileId == p).toList();
  @override
  Future<UploadContextDraft> saveUploadContext(
    UploadContextDraft d,
    int expected,
  ) async {
    if (failSave) throw StateError('offline disk');
    if ((drafts['${d.profileId}:${d.id}']?.revision ?? 0) != expected) {
      throw const RecordConflict();
    }
    final saved = d.copyWith(revision: expected + 1);
    drafts['${d.profileId}:${d.id}'] = saved;
    return saved;
  }

  @override
  Future<UploadContextDraft> confirmUploadContext(
    UploadContextDraft d,
    int expected,
    List<RecordMutation> mutations,
  ) async {
    final saved = d.copyWith(revision: expected + 1, confirmed: true);
    drafts['${d.profileId}:${d.id}'] = saved;
    return saved;
  }

  @override
  Future<List<String>> visitReasons(String p) async => reasons;
  @override
  Future<void> addVisitReason(String p, String r) async {
    if (failSave) throw StateError('disk');
    if (!reasons.contains(r)) reasons.add(r);
  }
}

void main() {
  test('raw draft and custom reason survive model recreation without confirming records', () async {
    final repo = MemoryContexts();
    var sequence = 0, confirmed = 0;
    UploadContextViewModel model() => UploadContextViewModel(
      draft: UploadContextDraft(id: 'd', profileId: 'p', selectionId: 'o'),
      newId: () => 'op-${sequence++}',
      repository: repo,
      confirm: (_, _) async {
        confirmed++;
        return false;
      },
    );
    final first = model();
    await first.load();
    first.set(UploadContextField.sampleDate, '2026-');
    first.set(UploadContextField.weight, '82,00');
    await first.addReason('Custom raw reason');
    await first.settled;
    first.dispose();
    final second = model();
    await second.load();
    expect(second.draft[UploadContextField.sampleDate], '2026-');
    expect(second.draft[UploadContextField.weight], '82,00');
    expect(second.customReasons, ['Custom raw reason']);
    expect(confirmed, 0);
    expect(await second.confirmContext(), isFalse);
    expect(second.invalid, isTrue);
    expect(confirmed, 0);
    second.dispose();
  });
  test('confirmation uses the same operation after failure and raw input resets it', () async {
    final repo = MemoryContexts();
    var sequence = 0;
    final operations = <String>[];
    final model = UploadContextViewModel(
      draft: UploadContextDraft(id: 'd', profileId: 'p', selectionId: 'o'),
      newId: () => 'op-${sequence++}',
      repository: repo,
      confirm: (_, operation) async {
        operations.add(operation);
        return false;
      },
    );
    await model.load();
    expect(await model.confirmContext(), isFalse);
    expect(await model.confirmContext(), isFalse);
    expect(operations, ['op-0', 'op-0']);
    model.set(UploadContextField.note, 'raw correction');
    await model.settled;
    await model.confirmContext();
    expect(operations.last, 'op-1');
    model.dispose();
  });
  test(
    'save failure remains visible and retry preserves latest draft',
    () async {
      final repo = MemoryContexts()..failSave = true;
      final model = UploadContextViewModel(
        draft: UploadContextDraft(id: 'd', profileId: 'p', selectionId: 'o'),
        newId: () => 'op',
        repository: repo,
      );
      model.set(UploadContextField.note, 'first');
      model.set(UploadContextField.note, 'latest');
      await model.settled;
      expect(model.saveFailed, isTrue);
      repo.failSave = false;
      expect(await model.saveDraft(), isTrue);
      expect(
        (await repo.readUploadContext('p', 'd'))![UploadContextField.note],
        'latest',
      );
      model.dispose();
    },
  );
}
