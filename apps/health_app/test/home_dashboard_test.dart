import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';
import 'package:health_app/features/summary/src/views/home_grid.dart';
import 'package:health_app/app/health_app.dart';
import 'package:health_app/features/records/records.dart';
import 'package:health_app/features/results/results.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:health_app/presentation/reference_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_preferences_repository.dart';
import 'support/memory_records_repository.dart';

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> launch(
  WidgetTester tester,
  MemoryPreferencesRepository store, {
  RecordsViewModel? records,
}) async {
  final settings = SettingsViewModel(repository: store);
  await settings.load();
  final catalog = await tester.runAsync(DemoCatalog.load);
  await tester.pumpWidget(
    HealthApp(settings: settings, catalog: catalog!, records: records),
  );
  await tester.pumpAndSettle();
}

void main() {
  final location = find.byKey(const Key('home-personal'));

  testWidgets('empty Home and example keep separate widgets and modes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.en,
        introductionCompleted: true,
      );
    final model = RecordsViewModel(
      repository: MemoryRecordsRepository(),
      newId: () => 'synthetic-id',
      clock: () => DateTime(2026, 12, 3),
    );
    await model.load();
    await launch(tester, store, records: model);
    expect(find.text('Add your first test'), findsOneWidget);
    expect(find.byKey(const Key('home-widget-metric:0-1')), findsNothing);
    await press(tester, find.text('View example'));
    expect(find.byKey(const Key('open-analysis-history')), findsOneWidget);
    // FR-009/SC-003: the demo marker and the return button sit above the
    // mode switch, matching #demoBar before #homeModes in index.html.
    final demoMarker = find.text('You are viewing demo data.');
    final backToOwn = find.text('Back to my data');
    expect(demoMarker, findsOneWidget);
    expect(backToOwn, findsOneWidget);
    expect(
      tester.getTopLeft(demoMarker).dy,
      lessThan(tester.getTopLeft(location).dy),
    );
    expect(
      tester.getTopLeft(backToOwn).dy,
      lessThan(tester.getTopLeft(location).dy),
    );
    await press(tester, location);
    expect(find.byKey(const Key('home-widget-metric:0-1')), findsOneWidget);
    expect(demoMarker, findsOneWidget);
    expect(backToOwn, findsOneWidget);
    expect(
      tester.getTopLeft(demoMarker).dy,
      lessThan(tester.getTopLeft(location).dy),
    );
    expect(
      tester.getTopLeft(backToOwn).dy,
      lessThan(tester.getTopLeft(location).dy),
    );
    await press(tester, backToOwn);
    expect(find.text('Add your first test'), findsOneWidget);
    expect(tester.widget<Semantics>(location).properties.selected, isFalse);
    expect(store.value.uiSelections['home.local.order'], isNull);
    expect(store.value.uiSelections['home.example.mode'], ['personal']);
  });

  testWidgets('demo branches offer one direct return to my data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.en,
        introductionCompleted: true,
      );
    final model = RecordsViewModel(
      repository: MemoryRecordsRepository(),
      newId: () => 'synthetic-id',
      clock: () => DateTime(2026, 12, 3),
    );
    await model.load();
    await launch(tester, store, records: model);
    await press(tester, find.text('View example'));
    final backToOwn = find.text('Back to my data');
    for (final key in ['nav-1', 'nav-3']) {
      await press(tester, find.byKey(Key(key)));
      expect(backToOwn, findsOneWidget, reason: key);
      if (key == 'nav-1') {
        final toolbar = find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Nearby doctors'),
        );
        expect(toolbar, findsOneWidget);
      }
    }
    for (final key in ['more-results', 'more-sharing']) {
      await press(tester, find.byKey(const Key('nav-4')));
      await press(tester, find.byKey(Key(key)));
      expect(backToOwn, findsOneWidget, reason: key);
      expect(find.text('Sign in'), findsNothing);
      if (key == 'more-results') {
        final notice = find.byKey(const Key('compact-example-notice'));
        final actions = find.byType(VisitHistoryActions);
        expect(tester.getTopLeft(notice).dx, closeTo(12, 1));
        expect(
          tester.getTopLeft(actions).dy - tester.getBottomLeft(notice).dy,
          inInclusiveRange(0, 15),
        );
        final reason = find.text('+ reason').first;
        final target = find
            .ancestor(of: reason, matching: find.byType(InkWell))
            .first;
        final reasonRow = find.byKey(tester.widget<InkWell>(target).key!);
        await press(tester, reason);
        await press(tester, find.text('Checkup').last);
        await press(
          tester,
          find.widgetWithText(FilledButton, 'Save on device'),
        );
        expect(
          find.descendant(of: reasonRow, matching: find.text('Checkup')),
          findsOneWidget,
        );
        expect(find.text('Checkup 2'), findsOneWidget);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        tester.view.physicalSize = const Size(320, 844);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('demo-visits-stacked')), findsOneWidget);
        expect(find.byKey(const Key('example-lab-visit-0')), findsOneWidget);
        expect(tester.takeException(), isNull);
        tester.view.physicalSize = const Size(390, 844);
        tester.platformDispatcher.textScaleFactorTestValue = 1;
        await tester.pumpAndSettle();
        await press(tester, find.byKey(const Key('example-lab-visit-0')));
        expect(find.text('06.10.26 · ИНВИТРО'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
    }
    await press(tester, backToOwn);
    expect(find.text('Add your first test'), findsOneWidget);
    expect(backToOwn, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard controls save order and format across restart', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.en,
        themeMode: AppThemeMode.dark,
        introductionCompleted: true,
        uiSelections: {
          'home.example.mode': ['personal'],
          'home.example.guide': ['seen'],
        },
      );
    await launch(tester, store);
    await press(tester, find.text('Customize'));
    final diary = find.widgetWithText(CheckboxListTile, 'Measurement diary');
    await press(tester, diary);
    final comparison = find.byKey(
      const ValueKey('home-format-system:0-comparison'),
    );
    await press(tester, comparison);
    await press(tester, find.widgetWithText(FilledButton, 'Done'));
    expect(store.value.uiSelections['home.example.formats'], ['system:0']);
    final systemCard = find.byKey(const Key('home-widget-system:0'));
    expect(
      find.descendant(of: systemCard, matching: find.text('HbA1c · %')),
      findsOneWidget,
    );
    for (final latest in ['6.7', '5.8']) {
      expect(
        find.descendant(of: systemCard, matching: find.text(latest)),
        findsOneWidget,
      );
    }
    expect(store.value.uiSelections['home.example.order']?.last, 'diary');
    await press(tester, find.text('Reorder'));
    final last = find.byKey(const Key('home-widget-diary'));
    await press(
      tester,
      find.descendant(of: last, matching: find.byTooltip('Move earlier')),
    );
    expect(store.value.uiSelections['home.example.order'], [
      'metric:0-1',
      'metric:0-0',
      'system:1',
      'diary',
      'system:0',
    ]);
    await tester.pumpWidget(const SizedBox());
    await launch(tester, store);
    expect(find.byKey(const Key('home-widget-diary')), findsOneWidget);
    expect(tester.widget<Semantics>(location).properties.selected, isTrue);
    expect(tester.takeException(), isNull);
  });
  testWidgets('guide visits ten steps and links expanded result rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.en,
        introductionCompleted: true,
      );
    await launch(tester, store);
    await press(tester, location);
    void step(int index) =>
        expect(find.text('Step $index of 10'), findsOneWidget);
    final next = find.widgetWithText(TextButton, 'Next');
    step(1);
    await press(tester, next);
    step(2);
    await press(
      tester,
      find.widgetWithText(CheckboxListTile, 'Measurement diary'),
    );
    await press(tester, next);
    step(3);
    await press(tester, find.widgetWithText(ChoiceChip, 'Indicators'));
    step(4);
    expect(find.byKey(const Key('home-metric-search')), findsOneWidget);
    await press(tester, next);
    step(5);
    await press(tester, next);
    step(6);
    await press(tester, next);
    step(7);
    await press(tester, find.widgetWithText(FilledButton, 'Done'));
    step(8);
    expect(store.value.uiSelections['home.example.order'], contains('diary'));
    await press(tester, find.widgetWithText(TextButton, 'Expand card'));
    final expanded = find.byKey(const Key('home-expanded-trend-system:1'));
    expect(expanded, findsOneWidget);
    await press(
      tester,
      find.byKey(const Key('home-system-indicator-metric:1-0')),
    );
    expect(
      tester.widget<ResultDetailView>(find.byType(ResultDetailView)).result.id,
      '1-0',
    );
    await press(tester, find.byTooltip('Close').last);
    await press(tester, next);
    step(9);
    await press(tester, next);
    step(10);
    await press(tester, find.widgetWithText(TextButton, 'Move later'));
    expect(store.value.uiSelections['home.example.order']?.first, 'metric:0-0');
    await press(tester, find.widgetWithText(TextButton, 'Close'));
    expect(find.text('Step 10 of 10'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('system format picker adapts to width and text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.ru,
        introductionCompleted: true,
      );
    await launch(tester, store);
    final heading = find.text('Показатели по системам');
    final picker = find.byKey(const Key('home-system-format-picker'));
    expect(heading, findsOneWidget);
    expect(picker, findsOneWidget);
    expect(
      tester.getCenter(picker).dy,
      closeTo(tester.getCenter(heading).dy, 2),
    );
    expect(
      tester.getCenter(picker).dx,
      greaterThan(tester.getCenter(heading).dx),
    );
    await press(tester, picker);
    await press(tester, find.text('Две последние сдачи').last);
    expect(
      find.descendant(of: picker, matching: find.text('Две последние сдачи')),
      findsOneWidget,
    );

    tester.view.physicalSize = const Size(320, 900);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    expect(heading, findsOneWidget);
    expect(picker, findsOneWidget);
    expect(
      tester.getTopLeft(picker).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(heading).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('first home shortcuts stay compact and grow with text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.ru,
        introductionCompleted: true,
      );
    final records = RecordsViewModel(
      repository: MemoryRecordsRepository(),
      newId: () => 'shortcut-fixture',
      clock: () => DateTime(2026, 12, 6),
    );
    await records.load();
    await launch(tester, store, records: records);
    final tiles = [
      find.byKey(const Key('create-profile')),
      find.byKey(const Key('home-diary')),
      find.byKey(const Key('home-event')),
    ];
    for (final tile in tiles) {
      expect(tester.getSize(tile).height, inInclusiveRange(60, 66));
    }
    tester.view.physicalSize = const Size(320, 900);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    for (final tile in tiles) {
      await tester.ensureVisible(tile);
      expect(tester.getSize(tile).height, greaterThan(66));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('history card shows the open-table action after the previews', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.en,
        introductionCompleted: true,
      );
    final model = RecordsViewModel(
      repository: MemoryRecordsRepository(),
      newId: () => 'synthetic-id',
      clock: () => DateTime(2026, 12, 3),
    );
    await model.load();
    await launch(tester, store, records: model);
    await press(tester, find.text('View example'));
    final card = find.byKey(const Key('open-analysis-history'));
    expect(card, findsOneWidget);
    final action = find.descendant(of: card, matching: find.text('Open table'));
    expect(action, findsOneWidget);
    // FR-009/SC-003: the action sits below the mini charts, like the
    // .home-history-action row after .home-history-previews in home-widgets.js.
    final previews = find.descendant(
      of: card,
      matching: find.byType(CustomPaint),
    );
    expect(previews, findsWidgets);
    for (final element in previews.evaluate().map((e) => e.widget)) {
      expect(
        tester.getTopLeft(action).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byWidget(element)).dy),
      );
    }
    // The chevron sits right next to the label, like .home-history-action,
    // not stretched to the far edge of the card.
    final chevron = find.descendant(
      of: card,
      matching: find.byIcon(Icons.chevron_right),
    );
    expect(chevron, findsOneWidget);
    final gap = tester.getTopLeft(chevron).dx - tester.getTopRight(action).dx;
    expect(gap, inInclusiveRange(0, 8));
    await press(tester, action);
    expect(find.byKey(const Key('history-period')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('system card headers preserve group color at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = MemoryPreferencesRepository()
      ..value = const AppPreferences(
        language: AppLanguage.en,
        themeMode: AppThemeMode.dark,
        introductionCompleted: true,
        uiSelections: {
          'home.example.mode': ['personal'],
        },
      );
    await launch(tester, store);
    final first = find.byKey(const Key('home-heading-system:0'));
    final second = find.byKey(const Key('home-heading-system:1'));
    Color? background(Finder header) =>
        (tester.widget<Ink>(header).decoration as BoxDecoration).color;
    expect(background(first), isNotNull);
    expect(background(second), isNotNull);
    expect(background(first), isNot(background(second)));
    final firstCard = find.byKey(const Key('home-widget-system:0'));
    final card = find.descendant(
      of: firstCard,
      matching: find.byType(PaperCard),
    );
    final cardBounds = tester.getRect(card);
    expect(tester.getTopLeft(first).dx, closeTo(cardBounds.left, 1));
    expect(tester.getTopRight(first).dx, closeTo(cardBounds.right, 1));
    final glucoseCard = find.byKey(const Key('home-widget-metric:0-1'));
    Finder glucoseChild(String key) =>
        find.descendant(of: glucoseCard, matching: find.byKey(Key(key)));
    for (final date in ['06.09.26', '06.10.26']) {
      final reading = tester.getCenter(
        glucoseChild('home-reference-reading-$date'),
      );
      final marker = tester.getCenter(
        glucoseChild('home-reference-marker-$date'),
      );
      expect(reading.dx, closeTo(marker.dx, 10));
      expect(
        date == '06.09.26' ? reading.dy < marker.dy : reading.dy > marker.dy,
        isTrue,
      );
    }
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    tester.view.physicalSize = const Size(320, 884);
    await tester.pumpAndSettle();
    expect(first, findsOneWidget);
    expect(second, findsOneWidget);
    final expand = find.descendant(
      of: firstCard,
      matching: find.byTooltip('Expand card'),
    );
    await press(tester, expand);
    expect(
      find.byKey(const Key('home-expanded-trend-system:0')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the next card fills the open space below the shorter card', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Center(
        child: SizedBox(
          width: 400,
          child: HomeGrid(
            columns: 2,
            spacing: 10,
            children: [
              HomeGridTile(
                columns: 1,
                child: SizedBox(key: Key('tall'), height: 170),
              ),
              HomeGridTile(
                columns: 1,
                child: SizedBox(key: Key('short'), height: 50),
              ),
              HomeGridTile(
                columns: 1,
                child: SizedBox(key: Key('next'), height: 50),
              ),
            ],
          ),
        ),
      ),
    );
    final shortCard = tester.getRect(find.byKey(const Key('short')));
    final nextCard = tester.getRect(find.byKey(const Key('next')));
    expect(nextCard.top, shortCard.bottom + 10);
    expect(nextCard.left, shortCard.left);
  });
}
