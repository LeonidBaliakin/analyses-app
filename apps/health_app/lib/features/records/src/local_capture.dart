import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../capture/capture.dart';
import 'records_view_model.dart';

/// Composition boundary owns optimistic revisions and transactional persistence.
Future<void> showLocalEventCapture(
  BuildContext context,
  RecordsViewModel model, {
  bool diary = false,
  void Function(BuildContext)? onSuggestMeasurement,
  DiaryTrendsBuilder? buildDiaryTrends,
}) async {
  final defaultName = AppLocalizations.of(context).labVisitDefaultProfile;
  final provisionalOwner = MedicalProfile(
    id: RecordsViewModel.profileId,
    name: defaultName,
  );
  var entry = model.profile;
  MedicalProfile currentProfile() =>
      (entry?.record as MedicalProfile?) ?? provisionalOwner;
  Future<bool> save(List<HealthRecord> records, String operation) async {
    final commands = [
      for (final r in records)
        RecordMutation(
          operationId: '$operation:${r.id}',
          record: r,
          expectedRevision: r is MedicalProfile ? entry?.revision ?? 0 : 0,
        ),
    ];
    if (!records.any((r) => r is MedicalProfile)) {
      return model.saveWithLocalOwner(
        commands,
        operationId: operation,
        defaultProfileName: defaultName,
      );
    }
    final saved = await model.saveBatch(commands);
    if (!saved && model.error == RecordsError.conflict) {
      await model.load();
      entry = model.profile;
    }
    return saved;
  }

  if (diary) {
    await showMeasurementDiary(
      context,
      onSuggestMeasurement: onSuggestMeasurement,
      buildTrends: buildDiaryTrends,
      profileId: RecordsViewModel.profileId,
      today: model.today,
      newId: model.newId,
      save: save,
      entries: model
          .ofKind(RecordKind.measurement)
          .map((e) => e.record as HomeMeasurement)
          .toList(),
    );
  } else {
    await showEventCapture(
      context,
      profile: currentProfile(),
      currentProfile: currentProfile,
      today: model.today,
      newId: model.newId,
      save: save,
    );
  }
}
