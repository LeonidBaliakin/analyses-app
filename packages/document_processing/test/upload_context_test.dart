import 'dart:convert';

import 'package:document_processing/document_processing.dart';
import 'package:medical_domain/medical_domain.dart';
import 'package:test/test.dart';

void main() {
  const profile = MedicalProfile(id: 'p', name: 'Synthetic profile');
  test('raw partial dates and exact decimal text round trip as unconfirmed context', () {
    final d = UploadContextDraft(
      id: 'd',
      profileId: 'p',
      selectionId: 'o',
      values: {
        UploadContextField.sampleDate: '2026-',
        UploadContextField.weight: '82,00',
        UploadContextField.illnessTemperature: '38,20',
      },
    );
    d.validate();
    final decoded = decodeUploadContext(
      jsonDecode(jsonEncode(encodeUploadContext(d))) as Map<String, dynamic>,
    );
    expect(decoded[UploadContextField.sampleDate], '2026-');
    expect(decoded[UploadContextField.weight], '82,00');
    expect(() => decoded.validate(confirmation: true), throwsFormatException);
  });
  test(
    'explicit confirmation keeps unknown illness dates and stable record IDs',
    () {
      final d = UploadContextDraft(
        id: 'd',
        profileId: 'p',
        selectionId: 'o',
        values: {
          UploadContextField.hadIllness: 'yes',
          UploadContextField.illnessName: 'Synthetic illness',
          UploadContextField.illnessTemperature: '38,20',
        },
      );
      final first =
          confirmedUploadContextRecords(d, profile, []).single
              as MedicalProfile;
      final second =
          confirmedUploadContextRecords(d, profile, []).single
              as MedicalProfile;
      expect(first.details!.events.single.id, second.details!.events.single.id);
      expect(first.details!.events.single.start, isNull);
      expect(first.details!.events.single.end, isNull);
      expect(
        first.details!.events.single.fields[ProfileEventField.temperature],
        '38,20',
      );
    },
  );
  test('hidden prior illness and ongoing course end fields do not create or block medical facts', () {
    final d = UploadContextDraft(
      id: 'd',
      profileId: 'p',
      selectionId: 'o',
      values: {
        UploadContextField.hadIllness: 'no',
        UploadContextField.illnessName: 'Hidden illness',
        UploadContextField.illnessStart: '2026-',
        UploadContextField.newMedicationName: 'Synthetic medicine',
        UploadContextField.newMedicationStart: '2026-11-28',
        UploadContextField.newMedicationMode: 'ongoing',
        UploadContextField.newMedicationExperience: 'repeatCourse',
        UploadContextField.newMedicationEnd: '2026-',
      },
    );
    final records = confirmedUploadContextRecords(d, profile, []);
    expect(records, hasLength(1));
    expect(
      (records.single as MedicationCourse).regimen,
      MedicationRegimen.ongoing,
    );
    expect((records.single as MedicationCourse).end, isNull);
    expect(
      (records.single as MedicationCourse).experience,
      MedicationExperience.repeatCourse,
    );
  });
  test('dated weight requires an explicit sample date and keeps original numeric precision', () {
    final d = UploadContextDraft(
      id: 'd',
      profileId: 'p',
      selectionId: 'o',
      values: {UploadContextField.weight: '82,00'},
    );
    expect(
      () => confirmedUploadContextRecords(d, profile, []),
      throwsA(isA<InvalidRecord>()),
    );
    final dated = d.copyWith(
      values: {...d.values, UploadContextField.sampleDate: '2026-11-28'},
    );
    final m =
        confirmedUploadContextRecords(dated, profile, []).single
            as HomeMeasurement;
    expect(m.value.raw, '82,00');
    expect(m.unit, 'kg');
  });
}
