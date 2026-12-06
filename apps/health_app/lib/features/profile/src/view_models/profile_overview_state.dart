import 'package:medical_domain/medical_domain.dart';

enum ProfileCompletion { empty, partial, filled }

/// Display projection. It never classifies medical results or infers diagnoses.
final class ProfileOverviewState {
  ProfileOverviewState(
    MedicalProfile profile,
    Iterable<MedicationCourse> medications,
    Iterable<HomeMeasurement> measurements,
  ) : details = profile.details ?? ProfileDetails(),
      medications = List.unmodifiable(medications),
      measurements = List.unmodifiable(measurements),
      birthDate = profile.birthDate;
  final ProfileDetails details;
  final CalendarDate? birthDate;
  final List<MedicationCourse> medications;
  final List<HomeMeasurement> measurements;
  int count(int section) => switch (section) {
    0 =>
      details.events.where((e) => e.kind == ProfileEventKind.complaint).length,
    1 => [
      birthDate?.toString() ?? '',
      details[ProfileField.sex],
      details[ProfileField.height],
    ].where((s) => s.isNotEmpty).length,
    2 => medications.length,
    3 =>
      measurements
          .where(
            (e) =>
                e.name.toLowerCase() == 'weight' ||
                e.name.toLowerCase() == 'вес',
          )
          .length,
    4 => details.events.where((e) => e.kind == ProfileEventKind.illness).length,
    5 =>
      details.events
          .where((e) => e.kind == ProfileEventKind.hospitalization)
          .length,
    6 => details.events.where((e) => e.kind == ProfileEventKind.allergy).length,
    7 => details.history.length,
    8 => [
      ProfileField.activity,
      ProfileField.stress,
      ProfileField.sleep,
      ProfileField.diet,
      ProfileField.smoking,
      ProfileField.alcohol,
    ].where((f) => details[f].isNotEmpty).length,
    _ => 0,
  };
  ProfileCompletion completion(int section) {
    final entries = switch (section) {
      0 => _eventFields(ProfileEventKind.complaint),
      1 => [
        birthDate != null,
        details[ProfileField.sex].isNotEmpty,
        (double.tryParse(details[ProfileField.height].replaceAll(',', '.')) ??
                0) >
            0,
      ],
      2 => medications.map((course) => course.name.trim().isNotEmpty).toList(),
      3 =>
        measurements
            .where(
              (entry) => ['weight', 'вес'].contains(entry.name.toLowerCase()),
            )
            .map(
              (entry) =>
                  (double.tryParse(entry.value.raw.replaceAll(',', '.')) ?? 0) >
                  0,
            )
            .toList(),
      4 => _eventFields(ProfileEventKind.illness),
      5 => _eventFields(ProfileEventKind.hospitalization),
      6 => _eventFields(ProfileEventKind.allergy),
      7 => [
        for (final kind in ProfileHistoryKind.values)
          details.history.any(
            (entry) => entry.kind == kind && entry.text.trim().isNotEmpty,
          ),
      ],
      8 => [
        for (final field in [
          ProfileField.city,
          ProfileField.activity,
          ProfileField.sleep,
          ProfileField.diet,
          ProfileField.smoking,
          ProfileField.alcohol,
        ])
          details[field].trim().isNotEmpty,
      ],
      _ => <bool>[],
    };
    if (entries.isNotEmpty && entries.every((present) => present)) {
      return ProfileCompletion.filled;
    }
    final measurementsEntered =
        section == 1 &&
        [
          ProfileField.waist,
          ProfileField.hips,
          ProfileField.chest,
        ].any((field) => details[field].trim().isNotEmpty);
    final hasRecords =
        [0, 2, 3, 4, 5, 6, 7].contains(section) && count(section) > 0;
    return entries.any((present) => present) ||
            measurementsEntered ||
            hasRecords
        ? ProfileCompletion.partial
        : ProfileCompletion.empty;
  }

  List<bool> _eventFields(ProfileEventKind kind) => [
    for (final event in details.events.where((event) => event.kind == kind))
      event.name.trim().isNotEmpty &&
          (kind == ProfileEventKind.allergy || event.start != null),
  ];

  int get completeness =>
      ((List.generate(
                    9,
                    completion,
                  ).where((state) => state == ProfileCompletion.filled).length /
                  9) *
              100)
          .round();
}
