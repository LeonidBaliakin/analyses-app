import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/data/catalog/visit_checklist_repository.dart';
import 'package:health_app/features/directory/directory.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/app/health_app.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:medical_domain/medical_domain.dart';
import 'package:provider_directory/provider_directory.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_preferences_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'prototype snapshot retains 17 specialties and 112 source rows',
    () async {
      final all = await loadVisitChecklists();
      expect(all, hasLength(17));
      expect(all.expand((c) => c.items), hasLength(112));
      expect(
        all.every(
          (c) => c.items.every((r) => r.ru.isNotEmpty && r.en.isNotEmpty),
        ),
        isTrue,
      );
    },
  );
  test('real records get no inferred expiry; urine glucose does not satisfy plasma glucose', () async {
    final m = VisitChecklistViewModel(
      load: loadVisitChecklists,
      specialtyId: 'prototype.терапевт',
      sourceSpecialty: 'терапевт',
      today: CalendarDate(2026, 11, 28),
      evidence: [
        ChecklistEvidence(
          name: 'Глюкоза',
          indicatorId: 'indicator.glucose.urine',
          date: CalendarDate(2026, 11, 27),
        ),
        ChecklistEvidence(
          name: 'Креатинин',
          indicatorId: 'indicator.creatinine.serum',
          date: CalendarDate(2020, 1, 1),
        ),
      ],
    );
    addTearDown(m.dispose);
    await m.refresh();
    expect(
      m.rows.firstWhere((r) => r.item.ru == 'Глюкоза').status,
      ChecklistStatus.missing,
    );
    final coded = VisitChecklistViewModel(
      load: loadVisitChecklists,
      specialtyId: 'prototype.нефролог',
      sourceSpecialty: 'нефролог',
      today: CalendarDate(2026, 11, 28),
      evidence: [
        ChecklistEvidence(
          name: 'Креатинин',
          indicatorId: 'indicator.creatinine.serum',
          date: CalendarDate(2020, 1, 1),
        ),
      ],
    );
    addTearDown(coded.dispose);
    await coded.refresh();
    expect(coded.rows.first.status, ChecklistStatus.present);
  });
  test('reference load retries and search adds only actual catalog IDs without clearing selection', () async {
    var fail = true;
    final m = VisitChecklistViewModel(
      load: () async {
        if (fail) throw StateError('offline asset');
        return loadVisitChecklists();
      },
      specialtyId: 'specialty.surgery',
      sourceSpecialty: 'Хирург',
      today: CalendarDate(2026, 11, 28),
      evidence: [],
    );
    addTearDown(m.dispose);
    await m.refresh();
    expect(m.failed, isTrue);
    fail = false;
    await m.refresh();
    expect(m.failed, isFalse);
    expect(m.rows, isNotEmpty);
    final directory = DirectoryViewModel(catalog: bundledDirectory());
    addTearDown(directory.dispose);
    directory.toggleTest('test.ferritin');
    directory.addRequestedTests({
      'test.urinalysis',
      'invalid',
    }, 'Unknown study');
    expect(
      directory.testIds,
      containsAll(['test.ferritin', 'test.urinalysis']),
    );
    expect(directory.testIds, isNot(contains('invalid')));
  });
  for (final lang in ['ru', 'en']) {
    testWidgets(
      'doctor checklist opens, survives resize and navigates to labs $lang',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final catalog = await tester.runAsync(DemoCatalog.load);
        final repo = MemoryPreferencesRepository()
          ..value = AppPreferences(
            language: lang == 'ru' ? AppLanguage.ru : AppLanguage.en,
            introductionCompleted: true,
          );
        final settings = SettingsViewModel(repository: repo);
        await settings.load();
        final directory = DirectoryViewModel(catalog: bundledDirectory());
        directory.selectSpecialty('specialty.surgery');
        await tester.pumpWidget(
          HealthApp(
            settings: settings,
            catalog: catalog!,
            directory: directory,
            initialLocation: '/doctors',
          ),
        );
        await tester.pumpAndSettle();
        final close = find.byTooltip(lang == 'ru' ? 'Закрыть' : 'Close');
        if (close.evaluate().isNotEmpty) {
          await tester.tap(close.last);
          await tester.pumpAndSettle();
        }
        final button = find
            .text(
              lang == 'ru' ? 'Какие анализы взять →' : 'Which tests to bring →',
            )
            .first;
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('checklist-row-0')), findsOneWidget);
        tester.view.physicalSize = const Size(900, 840);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('checklist-row-0')), findsOneWidget);
        expect(tester.takeException(), isNull);
        final findButton = find.text(
          lang == 'ru' ? 'Где сдать недостающие' : 'Find missing tests',
        );
        await tester.ensureVisible(findButton);
        await tester.tap(findButton);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('directory-lab-search')), findsOneWidget);
        expect(directory.testIds, isNotEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
