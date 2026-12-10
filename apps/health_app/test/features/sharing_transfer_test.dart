import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';
import 'package:health_app/features/sharing/sharing.dart';
import 'package:health_app/features/history/history.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:health_app/presentation/result_actions.dart';

final today = CalendarDate(2026, 11, 28);
HistoryPoint point(String date, String value, {String status = 'ok'}) =>
    HistoryPoint(
      date: CalendarDate.parse(date),
      value: value,
      status: status,
      unit: 'u',
      source: 'Synthetic laboratory',
    );
HistoryData source() => HistoryData(
  isDemo: true,
  rows: [
    HistoryRow(
      id: '0-0',
      name: 'Allowed synthetic sample',
      group: 'A',
      points: [
        point('2026-10-01', '1'),
        point('2026-11-15', '2', status: 'high'),
      ],
    ),
    HistoryRow(
      id: '1-0',
      name: 'Excluded synthetic sample',
      group: 'B',
      points: [point('2026-11-15', '3')],
    ),
  ],
  events: [
    HistoryEvent(
      id: 'before-first-sample',
      name: 'Synthetic context before sample',
      start: CalendarDate(2026, 11, 2),
      kind: HistoryEventKind.illness,
    ),
  ],
);
Widget harness(
  Widget child, {
  String language = 'ru',
  bool dark = false,
  double scale = 1,
  List<DisplayFeature> features = const [],
  VoidCallback? leaked,
}) => MaterialApp(
  locale: Locale(language),
  theme: dark ? AppTheme.dark : AppTheme.light,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => ResultActionsScope(
    notifier: ValueNotifier(0),
    inTests: (_) => false,
    inDoctors: (_) => false,
    toggleTest: (_) => leaked?.call(),
    toggleDoctor: (_) => leaked?.call(),
    findLabs: () => leaked?.call(),
    findDoctors: (_) => leaked?.call(),
    openVisit: (_, _) async {
      leaked?.call();
    },
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
        displayFeatures: features,
      ),
      child: UnobstructedPane(child: child!),
    ),
  ),
  home: Scaffold(body: child),
);
void main() {
  testWidgets(
    'local preview exports the selected snapshot without changing the example link',
    (tester) async {
      tester.view.physicalSize = const Size(480, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final catalog = await tester.runAsync(DemoCatalog.load);
      final model = SharingViewModel(today: today)..selectScope(1);
      addTearDown(model.dispose);
      HistoryPrintSnapshot? exported;
      await tester.pumpWidget(
        harness(
          SharingPage(
            catalog: catalog!,
            model: model,
            history: (_) => source(),
            exportPdf: (snapshot, _, _) async {
              exported = snapshot;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final link = find.byKey(const Key('sharing-open-example'));
      expect(tester.widget(link), isA<TextButton>());
      expect(find.text('Отправить'), findsOneWidget);
      final preview = find.byKey(const Key('sharing-preview'));
      await tester.ensureVisible(preview);
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(find.text('Allowed synthetic sample'), findsOneWidget);
      expect(find.text('Excluded synthetic sample'), findsNothing);
      await tester.tap(find.text('Анализы'));
      await tester.pumpAndSettle();
      final pdf = find.byKey(const Key('history-export'));
      await tester.ensureVisible(pdf);
      await tester.tap(pdf);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(PopupMenuItem<int>, 'Сохранить PDF'),
      );
      await tester.pumpAndSettle();
      expect(exported?.rows.map((row) => row.id), ['0-0']);
    },
  );

  test('preview freezes exact rows, dates, events and reset bounds', () {
    final vm = SharingViewModel(today: today);
    addTearDown(vm.dispose);
    final first = vm.demoLink;
    vm.selectDuration(1);
    expect(vm.demoLink, isNot(first));
    vm.selectPeriod(3);
    expect(vm.validPeriod, isFalse);
    expect(vm.demoLink, isNull);
    expect(vm.preview(source()).rows, isEmpty);
    vm.setFrom('2026-11-01');
    vm.setTo('2026-11-28');
    vm.selectScope(2);
    expect(vm.preview(source()).rows, isEmpty);
    vm.selectGroup(0);
    vm.includeEvents(true);
    final frozen = vm.preview(source()), bounds = vm.previewPeriod(source());
    expect(frozen.rows.map((r) => r.id), ['0-0']);
    expect(frozen.rows.single.points.single.value, '2');
    expect(frozen.events.single.id, 'before-first-sample');
    vm.selectGroup(1);
    vm.includeEvents(false);
    vm.setFrom('2020-01-01');
    expect(frozen.rows.length, 1);
    expect(frozen.events.length, 1);
    expect(() => frozen.rows.clear(), throwsUnsupportedError);
    final history = HistoryViewModel(
      frozen,
      today: today,
      period: bounds,
      allPeriod: bounds,
    )..toggleEvents();
    addTearDown(history.dispose);
    history.selectPeriod(HistoryPeriod.latest);
    expect(history.events, isEmpty);
    history.reset();
    final print = history.printSnapshot();
    expect(print.rows.map((r) => r.id), ['0-0']);
    expect(print.events.single.id, 'before-first-sample');
    expect(print.period.start, CalendarDate(2026, 11, 1));
  });
  test('outside filter includes any exceptional sample on latest day', () {
    final vm = SharingViewModel(today: today)..selectScope(1);
    addTearDown(vm.dispose);
    final data = HistoryData(
      rows: [
        HistoryRow(
          id: '0-0',
          name: 'Duplicate day',
          group: 'A',
          points: [
            point('2026-11-15', '9', status: 'high'),
            point('2026-11-15', '1'),
          ],
        ),
      ],
    );
    expect(vm.preview(data).rows.length, 1);
  });
  test('demo access guards direction and clears closed date on reopen', () {
    final vm = SharingViewModel(today: today);
    addTearDown(vm.dispose);
    vm.closeAccess('out-1');
    expect(vm.entries(incoming: false).first.closed, today);
    vm.reopenAccess('out-1');
    expect(vm.entries(incoming: false).first.closed, isNull);
    vm.reopenAccess('out-2');
    expect(vm.entries(incoming: false)[1].status, AccessStatus.expired);
    vm.closeAccess('in-1');
    vm.requestAccess('in-1');
    expect(vm.entries(incoming: true).first.status, AccessStatus.open);
    vm.requestAccess('in-3');
    vm.requestAccess('in-3');
    expect(vm.entries(incoming: true)[2].status, AccessStatus.requested);
  });
  for (final language in ['ru', 'en']) {
    testWidgets(
      'frozen preview detail cannot reach editable source $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final vm = SharingViewModel(today: today)
          ..selectScope(2)
          ..selectGroup(0);
        addTearDown(vm.dispose);
        var leaked = 0;
        final frozen = vm.preview(source());
        final child = ReadOnlySharedPage(
          data: frozen,
          today: today,
          subject: 'Synthetic recipient',
          period: vm.previewPeriod(source()),
        );
        await tester.pumpWidget(
          harness(child, language: language, leaked: () => leaked++),
        );
        await tester.pumpAndSettle();
        expect(find.text('Excluded synthetic sample'), findsNothing);
        await tester.tap(find.text('Allowed synthetic sample').first);
        await tester.pumpAndSettle();
        expect(find.textContaining('2026-11-15 · 2 u'), findsWidgets);
        expect(
          find.text(
            language == 'ru' ? 'Добавить к сдаче' : 'Add to tests to take',
          ),
          findsNothing,
        );
        for (final size in [
          const Size(844, 390),
          const Size(1024, 768),
          const Size(320, 640),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        expect(leaked, 0);
      },
    );
    testWidgets(
      'sharing input and access list survive hinge and large text $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final catalog = await tester.runAsync(DemoCatalog.load),
            vm = SharingViewModel(today: today)
              ..selectPeriod(3)
              ..setFrom('2026-11-01')
              ..setTo('2026-11-28');
        addTearDown(vm.dispose);
        final child = SharingPage(
          catalog: catalog!,
          model: vm,
          history: (_) => source(),
        );
        await tester.pumpWidget(harness(child, language: language));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const PageStorageKey('share-options')));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNWidgets(2));
        await tester.enterText(find.byType(TextField).first, '2026-11-');
        await tester.pumpAndSettle();
        for (final size in [
          const Size(320, 640),
          const Size(844, 390),
          const Size(900, 844),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            harness(
              child,
              language: language,
              dark: true,
              scale: 2,
              features: size.width == 900
                  ? [
                      const DisplayFeature(
                        bounds: Rect.fromLTWH(440, 0, 20, 844),
                        type: DisplayFeatureType.hinge,
                        state: DisplayFeatureState.postureHalfOpened,
                      ),
                    ]
                  : const [],
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<TextField>(find.byType(TextField).first)
                .controller!
                .text,
            '2026-11-',
          );
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(
          harness(
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: DemoAccessList(model: vm, incoming: false),
              ),
            ),
            language: language,
            dark: true,
            scale: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final close = find
            .text(language == 'ru' ? 'Закрыть доступ' : 'Close access')
            .first;
        await tester.ensureVisible(close);
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(vm.entries(incoming: false).first.status, AccessStatus.closed);
      },
    );
  }
}
