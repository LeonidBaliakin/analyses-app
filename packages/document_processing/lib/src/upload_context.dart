import 'package:medical_domain/medical_domain.dart';

/// User-entered context kept separately from OCR output and confirmed records.
enum UploadContextField {
  sampleDate,
  reason,
  fasting,
  note,
  hadIllness,
  illnessName,
  illnessStart,
  illnessEnd,
  illnessTemperature,
  illnessAntibiotics,
  weight,
  newMedicationName,
  newMedicationStart,
  newMedicationEnd,
  newMedicationMode,
  newMedicationDosage,
  newMedicationSchedule,
  newMedicationPrescriber,
  newMedicationReason,
  newMedicationExperience,
}

final class UploadContextDraft {
  UploadContextDraft({
    required this.id,
    required this.profileId,
    required this.selectionId,
    Map<UploadContextField, String> values = const {},
    Iterable<String> originalMedicationIds = const [],
    Iterable<String> selectedMedicationIds = const [],
    this.revision = 0,
    this.confirmed = false,
    this.confirmationOperationId = '',
  }) : values = Map.unmodifiable(values),
       originalMedicationIds = Set.unmodifiable(originalMedicationIds),
       selectedMedicationIds = Set.unmodifiable(selectedMedicationIds);
  final String id, profileId, selectionId, confirmationOperationId;
  final Map<UploadContextField, String> values;
  final Set<String> originalMedicationIds, selectedMedicationIds;
  final int revision;
  final bool confirmed;
  String operator [](UploadContextField f) => values[f] ?? '';
  Set<String> get stoppedMedicationIds =>
      originalMedicationIds.difference(selectedMedicationIds);
  UploadContextDraft copyWith({
    Map<UploadContextField, String>? values,
    Iterable<String>? selectedMedicationIds,
    int? revision,
    bool? confirmed,
    String? confirmationOperationId,
  }) => UploadContextDraft(
    id: id,
    profileId: profileId,
    selectionId: selectionId,
    values: values ?? this.values,
    originalMedicationIds: originalMedicationIds,
    selectedMedicationIds: selectedMedicationIds ?? this.selectedMedicationIds,
    revision: revision ?? this.revision,
    confirmed: confirmed ?? this.confirmed,
    confirmationOperationId:
        confirmationOperationId ?? this.confirmationOperationId,
  );
  void validate({bool confirmation = false}) {
    if (id.isEmpty ||
        profileId.isEmpty ||
        selectionId.isEmpty ||
        revision < 0 ||
        values.values.any((v) => v.length > 4000) ||
        !originalMedicationIds.containsAll(selectedMedicationIds)) {
      throw const InvalidRecord('uploadContext');
    }
    if (![
          '',
          'yes',
          'no',
          'unknown',
        ].contains(this[UploadContextField.fasting]) ||
        !['', 'yes', 'no'].contains(this[UploadContextField.hadIllness]) ||
        ![
          '',
          'course',
          'ongoing',
        ].contains(this[UploadContextField.newMedicationMode])) {
      throw const InvalidRecord('uploadContext');
    }
    if (![
      '',
      ...MedicationExperience.values.map((e) => e.name),
    ].contains(this[UploadContextField.newMedicationExperience])) {
      throw const InvalidRecord('experience');
    }
    if (confirmation) {
      final dates = [
        UploadContextField.sampleDate,
        if (this[UploadContextField.hadIllness] == 'yes') ...[
          UploadContextField.illnessStart,
          UploadContextField.illnessEnd,
        ],
        if (this[UploadContextField.newMedicationName].trim().isNotEmpty) ...[
          UploadContextField.newMedicationStart,
          if (this[UploadContextField.newMedicationMode] != 'ongoing')
            UploadContextField.newMedicationEnd,
        ],
      ];
      for (final f in dates) {
        if (this[f].isNotEmpty) CalendarDate.parse(this[f]);
      }
    }
  }
}

Map<String, Object?> encodeUploadContext(UploadContextDraft d) => {
  'format': 1,
  'id': d.id,
  'profileId': d.profileId,
  'selectionId': d.selectionId,
  'revision': d.revision,
  'confirmed': d.confirmed,
  'confirmationOperationId': d.confirmationOperationId,
  'values': {for (final e in d.values.entries) e.key.name: e.value},
  'originalMedicationIds': d.originalMedicationIds.toList()..sort(),
  'selectedMedicationIds': d.selectedMedicationIds.toList()..sort(),
};
UploadContextDraft decodeUploadContext(Map<String, dynamic> j) {
  if (j['format'] != 1) {
    throw const FormatException('Unsupported upload context');
  }
  final d = UploadContextDraft(
    id: j['id'] as String,
    profileId: j['profileId'] as String,
    selectionId: j['selectionId'] as String,
    revision: j['revision'] as int,
    confirmed: j['confirmed'] as bool,
    confirmationOperationId: j['confirmationOperationId'] as String,
    values: {
      for (final e in (j['values'] as Map).entries)
        UploadContextField.values.byName(e.key as String): e.value as String,
    },
    originalMedicationIds: (j['originalMedicationIds'] as List).cast<String>(),
    selectedMedicationIds: (j['selectedMedicationIds'] as List).cast<String>(),
  );
  d.validate();
  return d;
}

/// Drafts and suggestion vocabulary remain local; confirmed event mutations use
/// the existing history/outbox transaction. No new medical wire payload exists.
abstract interface class UploadContextRepository {
  Future<UploadContextDraft?> readUploadContext(String profileId, String id);
  Future<List<UploadContextDraft>> uploadContexts(String profileId);
  Future<UploadContextDraft> saveUploadContext(
    UploadContextDraft draft,
    int expectedRevision,
  );
  Future<UploadContextDraft> confirmUploadContext(
    UploadContextDraft draft,
    int expectedRevision,
    List<RecordMutation> mutations,
  );
  Future<List<String>> visitReasons(String profileId);
  Future<void> addVisitReason(String profileId, String reason);
}

/// Constructing these records is only allowed from the explicit confirmation
/// command. Unknown illness dates stay unknown; dated records require a date.
List<HealthRecord> confirmedUploadContextRecords(
  UploadContextDraft d,
  MedicalProfile profile,
  List<MedicationCourse> courses,
) {
  d.validate(confirmation: true);
  if (d.profileId != profile.id) throw const InvalidRecord('profile');
  CalendarDate? date(UploadContextField f) =>
      d[f].trim().isEmpty ? null : CalendarDate.parse(d[f]);
  final sample = date(UploadContextField.sampleDate), result = <HealthRecord>[];
  if (d[UploadContextField.hadIllness] == 'yes') {
    final event = ProfileEvent(
      id: 'upload-${d.id}-illness',
      kind: ProfileEventKind.illness,
      name: d[UploadContextField.illnessName],
      start: date(UploadContextField.illnessStart),
      end: date(UploadContextField.illnessEnd),
      fields: {
        if (d[UploadContextField.illnessTemperature].isNotEmpty)
          ProfileEventField.temperature:
              d[UploadContextField.illnessTemperature],
        if (d[UploadContextField.illnessAntibiotics].isNotEmpty)
          ProfileEventField.antibiotics:
              d[UploadContextField.illnessAntibiotics],
      },
    );
    final details = profile.details ?? ProfileDetails();
    result.add(
      profile.copyWith(
        details: details.copyWith(
          events: [...details.events.where((e) => e.id != event.id), event],
        ),
      ),
    );
  }
  if (d[UploadContextField.newMedicationName].trim().isNotEmpty) {
    final start = date(UploadContextField.newMedicationStart);
    if (start == null) throw const InvalidRecord('start');
    final ongoing = d[UploadContextField.newMedicationMode] == 'ongoing';
    result.add(
      MedicationCourse(
        id: 'upload-${d.id}-medication',
        profileId: profile.id,
        name: d[UploadContextField.newMedicationName],
        start: start,
        end: ongoing ? null : date(UploadContextField.newMedicationEnd),
        regimen: ongoing ? MedicationRegimen.ongoing : MedicationRegimen.course,
        dosage: d[UploadContextField.newMedicationDosage],
        schedule: d[UploadContextField.newMedicationSchedule],
        prescribedBy: d[UploadContextField.newMedicationPrescriber],
        reason: d[UploadContextField.newMedicationReason],
        experience: d[UploadContextField.newMedicationExperience].isEmpty
            ? null
            : MedicationExperience.values.byName(
                d[UploadContextField.newMedicationExperience],
              ),
      ),
    );
  }
  if (d[UploadContextField.weight].trim().isNotEmpty) {
    if (sample == null) throw const InvalidRecord('date');
    result.add(
      HomeMeasurement(
        id: 'upload-${d.id}-weight',
        profileId: profile.id,
        name: 'Weight',
        value: SourceValue(
          d[UploadContextField.weight],
          ResultValueKind.numeric,
        ),
        date: sample,
        unit: 'kg',
        source: 'orange-of-health:upload-context:${d.selectionId}',
      ),
    );
  }
  for (final id in d.stoppedMedicationIds) {
    final c = courses
        .where((c) => c.id == id && c.profileId == profile.id)
        .singleOrNull;
    if (c == null || sample == null) throw const InvalidRecord('medication');
    result.add(
      MedicationCourse(
        id: c.id,
        profileId: c.profileId,
        name: c.name,
        start: c.start,
        end: sample,
        regimen: MedicationRegimen.course,
        dosage: c.dosage,
        schedule: c.schedule,
        prescribedBy: c.prescribedBy,
        reason: c.reason,
        experience: c.experience,
        notes: c.notes,
      ),
    );
  }
  for (final r in result) {
    r.validate();
  }
  return List.unmodifiable(result);
}
