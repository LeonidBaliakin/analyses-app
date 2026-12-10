import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/history/history.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../app_test.dart' as navigation;

HistoryData data() => HistoryData(
  rows: [
    for (var i = 0; i < 30; i++)
      HistoryRow(
        id: '$i',
        name: 'Synthetic marker $i',
        group: 'Synthetic group',
        points: [
          for (var month = 1; month < 12; month++)
            HistoryPoint(
              date: CalendarDate(2026, month, 1),
              value: '$i,00',
              unit: 'original unit',
            ),
        ],
      ),
  ],
  events: [
    HistoryEvent(
      id: 'med',
      name: 'Synthetic medicine',
      start: CalendarDate(2025, 1, 1),
      kind: HistoryEventKind.medication,
    ),
  ],
);
Widget app(
  HistoryViewModel model,
  String language, {
  VoidCallback? export,
  ValueChanged<HistoryRow>? onOpen,
}) => MaterialApp(
  locale: Locale(language),
  theme: language == 'ru' ? AppTheme.light : AppTheme.dark,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: AnalysisHistoryView(
      model: model,
      onExport: export,
      onOpenRow: onOpen,
    ),
  ),
);

void main() {
  test('same-day visits stay separate and selected filters restore', () {
    final day = CalendarDate(2026, 12, 2);
    final data = HistoryData(
      rows: [
        HistoryRow(
          id: 'indicator',
          name: 'Synthetic',
          group: 'Example',
          points: [
            HistoryPoint(
              date: day,
              visitId: 'morning',
              visitMinuteOfDay: 480,
              value: '2.1',
            ),
            HistoryPoint(
              date: day,
              visitId: 'evening',
              visitMinuteOfDay: 1080,
              value: '4.2',
            ),
          ],
        ),
      ],
    );
    List<String>? preferences;
    final original = HistoryViewModel(
      data,
      today: day,
      savePreferences: (saved) => preferences = saved,
    );
    expect(original.visits.map(historyVisitTime), ['08:00', '18:00']);
    original.selectPeriod(HistoryPeriod.latest);
    original.select('indicator');
    original.toggleEvents();
    original.setManualRotation('portrait');
    final restored = HistoryViewModel(
      data,
      today: day,
      preferences: preferences,
    );
    expect(restored.visits.single.id, 'evening');
    expect(restored.selected, {'indicator'});
    expect(restored.showEvents, isTrue);
    expect(restored.manualRotation, 'portrait');
    expect(restored.printSnapshot().rows.single.points.single.value, '4.2');
    original.selectPeriod(HistoryPeriod.recent);
    expect(original.printSnapshot().visits, hasLength(2));
    addTearDown(original.dispose);
    addTearDown(restored.dispose);
  });

  testWidgets('direct history link returns to summary', (tester) async {
    await navigation.launch(tester, initialLocation: '/history');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('system-search')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history appends a shared unit only when the name lacks it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final day = CalendarDate(2026, 12, 2);
    final rows = [
      for (final (name, unit) in [
        ('Нейтрофилы, %', '%'),
        ('Эозинофилы (%)', '%'),
        ('Ферритин (нг/мл)', 'нг/мл'),
        ('Лейкоциты', 'тыс/мкл'),
        ('Hb, %', '%'),
      ])
        HistoryRow(
          id: name,
          name: name,
          group: 'Кровь',
          points: [HistoryPoint(date: day, value: '5.30', unit: unit)],
        ),
    ];
    final model = HistoryViewModel(HistoryData(rows: rows), today: day);
    addTearDown(model.dispose);
    await tester.pumpWidget(app(model, 'ru'));
    await tester.pumpAndSettle();

    expect(find.text('Нейтрофилы, %', findRichText: true), findsOneWidget);
    expect(find.text('Эозинофилы (%)', findRichText: true), findsOneWidget);
    expect(find.text('Ферритин (нг/мл)', findRichText: true), findsOneWidget);
    expect(find.text('Лейкоциты, тыс/мкл', findRichText: true), findsOneWidget);
    expect(find.text('5.30'), findsNWidgets(5));
    expect(model.printSnapshot().rows.first.points.single.unit, '%');
    final compactRow = find.byKey(const ValueKey('history-row-Hb, %'));
    expect(tester.getSize(compactRow).height, lessThan(30));
  });

  testWidgets('history shows only complete visit columns at viewport edges', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final model = HistoryViewModel(data(), today: CalendarDate(2026, 11, 27));
    addTearDown(model.dispose);
    await tester.pumpWidget(app(model, 'ru'));
    await tester.pumpAndSettle();

    final scroll = find.byKey(const Key('history-horizontal'));
    final controller = tester.widget<SingleChildScrollView>(scroll).controller!;
    Rect displayedColumns() {
      final columns = find.byKey(const Key('history-visit-columns'));
      return tester
          .widget<ClipRect>(columns)
          .clipper!
          .getClip(tester.getSize(columns));
    }

    // At 480 dp the latest four 68 dp columns fit completely. The previous
    // column was partially painted at the left edge of the viewport.
    expect(controller.offset, controller.position.maxScrollExtent);
    expect(displayedColumns().left, 7 * 68);
    expect(displayedColumns().right, 11 * 68);

    await tester.drag(scroll, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(displayedColumns().left, lessThan(7 * 68));
    expect(displayedColumns().left % 68, 0);
    expect(displayedColumns().right % 68, 0);

    tester.view.physicalSize = const Size(320, 884);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    await tester.drag(scroll, const Offset(45, 0));
    await tester.pumpAndSettle();
    expect(displayedColumns().width, greaterThan(0));
    expect(displayedColumns().left, greaterThanOrEqualTo(controller.offset));
    expect(
      displayedColumns().right,
      lessThanOrEqualTo(
        controller.offset + controller.position.viewportDimension,
      ),
    );
    expect(tester.takeException(), isNull);
  });
  for (final language in ['ru', 'en']) {
    testWidgets(
      'selection survives collapsed search, rotation, keyboard and resize $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final m = HistoryViewModel(data(), today: CalendarDate(2026, 11, 27));
        addTearDown(m.dispose);
        await tester.pumpWidget(app(m, language));
        await tester.pumpAndSettle();
        final name = find.byKey(const ValueKey('history-row-0'));
        final left = tester.getTopLeft(name).dx;
        await tester.drag(
          find.byKey(const Key('history-horizontal')),
          const Offset(-400, 0),
        );
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(name).dx, left);
        await tester.tap(find.byKey(const Key('history-search-toggle')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('history-search')),
          'Synthetic marker 0',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('history-select-0')));
        await tester.pumpAndSettle();
        tester.testTextInput.hide();
        await tester.tap(find.byKey(const Key('history-search-toggle')));
        await tester.pumpAndSettle();
        expect(m.selected, {'0'});
        expect(find.byKey(const ValueKey('history-row-0')), findsOneWidget);
        expect(find.byKey(const ValueKey('history-row-1')), findsNothing);
        await tester.tap(find.byKey(const Key('history-events-toggle')));
        await tester.pumpAndSettle();
        expect(find.text('Synthetic medicine'), findsOneWidget);
        await tester.tap(find.byKey(const Key('history-rotate')));
        await tester.pumpAndSettle();
        expect(m.selected, {'0'});
        tester.view.physicalSize = const Size(1024, 768);
        await tester.pumpAndSettle();
        expect(m.selected, {'0'});
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const Key('history-search-toggle')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(InputChip),
            matching: find.text('Synthetic marker 0'),
          ),
        );
        await tester.pumpAndSettle();
        if (m.selected.isNotEmpty) {
          await tester.tap(
            find
                .descendant(
                  of: find.byType(InputChip),
                  matching: find.byType(Icon),
                )
                .last,
          );
          await tester.pumpAndSettle();
        }
        expect(m.selected, isEmpty);
      },
    );
    for (final size in [const Size(320, 640), const Size(844, 390)]) {
      testWidgets('history controls fit 200% text and events $language $size', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final m = HistoryViewModel(data(), today: CalendarDate(2026, 11, 27))
          ..toggleEvents();
        addTearDown(m.dispose);
        await tester.pumpWidget(app(m, language, export: () {}));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('history-period')));
        await tester.pumpAndSettle();
        final recent = find.text(
          language == 'ru' ? 'Две последние' : 'Latest two visits',
        );
        await tester.ensureVisible(recent);
        await tester.tap(recent);
        await tester.pumpAndSettle();
        expect(m.dates, hasLength(2));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
