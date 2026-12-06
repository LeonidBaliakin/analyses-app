import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/capture/src/event_capture_view.dart';
import 'package:health_app/features/capture/capture.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../records_flow_test.dart' show launch, tap;
import '../support/memory_records_repository.dart';

void main() {
  testWidgets('first pressure saves the owner and complete pair together', (
    tester,
  ) async {
    final repo = MemoryRecordsRepository();
    await launch(tester, repo, language: AppLanguage.ru);
    await tap(tester, find.text('Дневник измерений'));
    await tap(tester, find.byType(DropdownButtonFormField<DiaryKind>));
    await tap(tester, find.text('Давление').last);
    final first = find.byKey(const ValueKey('diary-0-pressure-first'));
    final second = find.byKey(const ValueKey('diary-0-pressure-second'));
    final save = find.text('Сохранить измерение');
    await tester.ensureVisible(first);
    await tester.enterText(first, '123');
    await tap(tester, save);
    expect(repo.entries, isEmpty);
    await tester.ensureVisible(second);
    await tester.enterText(second, '81');
    await tap(tester, save);
    expect(repo.entries['local-profile']!.record, isA<MedicalProfile>());
    final values = repo.entries.values
        .map((entry) => entry.record)
        .whereType<HomeMeasurement>()
        .toList();
    expect(values.map((item) => item.value.raw).toSet(), {'123', '81'});
    expect(
      values.map((item) => DiaryPressurePart.of(item)!.pairId(item.id)).toSet(),
      {DiaryPressurePart.systolic.pairId(values.first.id)},
    );
  });

  testWidgets(
    'a first event opens directly and creates the owner at confirmation',
    (tester) async {
      final repo = MemoryRecordsRepository();
      await launch(tester, repo, language: AppLanguage.ru);
      await tap(tester, find.text('Добавить событие'));
      const story = 'Вчера болел ОРВИ';
      await tester.enterText(find.byKey(const ValueKey('event-story')), story);
      await tap(tester, find.text('Проверить записи'));
      expect(repo.entries, isEmpty);
      await tap(tester, find.text('Подтвердить и сохранить'));
      final profile = repo.entries['local-profile']!.record as MedicalProfile;
      expect(profile.details!.events.single.name, contains('ОРВИ'));
      expect(repo.mutations, hasLength(1));
    },
  );

  testWidgets(
    'event story survives folding, review is separate from atomic confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = MemoryRecordsRepository();
      repo.entries['local-profile'] = const RecordEntry(
        MedicalProfile(
          id: 'local-profile',
          name: 'Synthetic',
          history: 'Original',
        ),
        1,
      );
      await launch(tester, repo, language: AppLanguage.ru);
      await tap(tester, find.text('Добавить событие'));
      const story = 'Вчера болел ОРВИ; вчера принимал витамин D';
      await tester.enterText(find.byKey(const ValueKey('event-story')), story);
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.text(story), findsOneWidget);
      await tap(tester, find.text('Проверить записи'));
      expect(repo.mutations, isEmpty);
      final m = tester
          .widget<EventCaptureView>(find.byType(EventCaptureView))
          .model;
      expect(m.rows, hasLength(2));
      repo.writeGate = Completer<void>();
      await tap(tester, find.text('Подтвердить и сохранить'));
      expect(m.saving, isTrue);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Подтвердить и сохранить'),
            )
            .onPressed,
        isNull,
      );
      repo.writeGate!.complete();
      await tester.pumpAndSettle();
      expect(repo.mutations, hasLength(2));
      expect(
        repo.entries.values.where((e) => e.record is MedicationCourse),
        hasLength(1),
      );
      final p = repo.entries['local-profile']!.record as MedicalProfile;
      expect(p.history, 'Original');
      expect(p.details!.events.single.name, contains('ОРВИ'));
      expect(
        p.details!.events.single.fields[ProfileEventField.sourceText],
        contains('Вчера болел ОРВИ'),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
