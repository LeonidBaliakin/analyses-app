import 'dart:async';
import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/results/results.dart';
import 'package:health_app/features/results/src/view_models/result_presentation.dart';
import 'package:health_app/features/results/src/view_models/system_results_view_model.dart';
import 'package:health_app/features/results/src/view_models/system_guidance.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:health_app/presentation/result_actions.dart';
import 'package:material_ui/material_ui.dart';

Widget harness(
  Widget child, {
  required ValueNotifier<Set<String>> tests,
  required ValueNotifier<Set<String>> doctors,
  required ValueChanged<int> opened,
  String language = 'ru',
  bool dark = false,
  double scale = 1,
  List<DisplayFeature> features = const [],
  Future<void> Function(List<String>)? takeAgain,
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
    notifier: Listenable.merge([tests, doctors]),
    takeAgain: takeAgain,
    inTests: (id) => tests.value.contains(id),
    inDoctors: (id) => doctors.value.contains(id),
    toggleTest: (id) => tests.value = tests.value.contains(id)
        ? ({...tests.value}..remove(id))
        : {...tests.value, id},
    toggleDoctor: (id) => doctors.value = doctors.value.contains(id)
        ? ({...doctors.value}..remove(id))
        : {...doctors.value, id},
    findLabs: () {},
    findDoctors: (_) {},
    openVisit: (_, visit) async => opened(visit),
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
        displayFeatures: features,
      ),
      child: UnobstructedPane(child: child!),
    ),
  ),
  home: Scaffold(
    body: SingleChildScrollView(
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    ),
  ),
);
DemoPoint point(String raw, String date, {double value = 1}) =>
    DemoPoint.fromJson({
      'i': 0,
      'd': date,
      'raw': raw,
      'val': value,
      'st': 'ok',
    });
DemoResult result(String raw, {double? low = 1, double? high = 2}) =>
    DemoResult.fromJson({
      'gi': 0,
      'ri': 0,
      'n': 'Synthetic',
      'u': 'unit',
      'ref': '1–2',
      'st': 'ok',
      'lo': low,
      'hi': high,
      'pts': [
        {'i': 0, 'd': '01.01.26', 'raw': raw, 'val': 1.5, 'st': 'ok'},
      ],
    });
void main() {
  test('source numeric delta uses decimal text and never coerces comparison or same-day values', () {
    expect(
      demoResultDelta(point('1,0100', '02.01.26'), point('1,0000', '01.01.26')),
      '+0,01',
    );
    expect(
      demoResultDelta(point('0.10', '02.01.26'), point('0.30', '01.01.26')),
      '−0.2',
    );
    expect(
      demoResultDelta(point('0,00', '02.01.26'), point('0,00', '01.01.26')),
      '=',
    );
    expect(
      demoResultDelta(point('< 0,0100', '02.01.26'), point('1', '01.01.26')),
      isNull,
    );
    expect(
      demoResultDelta(point('3', '01.01.26'), point('1', '01.01.26')),
      isNull,
    );
    expect(DemoReferenceScale(result('< 0,01')).valid, isFalse);
    expect(DemoReferenceScale(result('1.5')).valid, isTrue);
    expect(
      DemoReferenceScale(result('1.5', low: null, high: null)).valid,
      isFalse,
    );
  });
  for (final language in ['ru', 'en']) {
    testWidgets(
      'system expansion and explanation survive resizing and selected actions $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final catalog = await tester.runAsync(DemoCatalog.load),
            tests = ValueNotifier(<String>{}),
            doctors = ValueNotifier(<String>{});
        addTearDown(tests.dispose);
        addTearDown(doctors.dispose);
        final system = catalog!.systems.first, first = system.results.first;
        int? opened;
        final child = SystemResultsView(catalog: catalog, system: system);
        await tester.pumpWidget(
          harness(
            child,
            tests: tests,
            doctors: doctors,
            opened: (v) => opened = v,
            language: language,
          ),
        );
        await tester.pumpAndSettle();
        final model = SystemResultsViewModel(system);
        expect(model.expanded(first.id), isTrue);
        model.toggle(first.id);
        expect(model.expanded(first.id), isFalse);
        model.dispose();
        final explain = find.byKey(ValueKey('result-explain-${first.id}'));
        await tester.ensureVisible(explain);
        await tester.tap(explain);
        await tester.pumpAndSettle();
        expect(
          find.byKey(ValueKey('result-explanation-${first.id}')),
          findsOneWidget,
        );
        for (final size in [
          const Size(844, 390),
          const Size(1024, 768),
          const Size(320, 640),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            find.byKey(ValueKey('result-explanation-${first.id}')),
            findsOneWidget,
          );
        }
        final date = find.byKey(
          ValueKey('result-blank-${first.id}-${first.points.last.visit}'),
        );
        await tester.ensureVisible(date);
        await tester.tap(date);
        await tester.pumpAndSettle();
        expect(opened, first.points.last.visit);
        final add = find
            .text(
              language == 'ru' ? 'Добавить к сдаче' : 'Add to tests to take',
            )
            .first;
        await tester.ensureVisible(add);
        await tester.tap(add);
        await tester.pumpAndSettle();
        expect(tests.value, contains(first.id));
        await tester.pumpWidget(
          harness(
            child,
            tests: tests,
            doctors: doctors,
            opened: (v) => opened = v,
            language: language,
            dark: true,
            scale: 2,
            features: [
              const DisplayFeature(
                bounds: Rect.fromLTWH(145, 0, 20, 640),
                type: DisplayFeatureType.hinge,
                state: DisplayFeatureState.postureHalfOpened,
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'source system guidance stays demo-only and repeats the full explicit plan',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final catalog = await tester.runAsync(DemoCatalog.load),
          tests = ValueNotifier(<String>{}),
          doctors = ValueNotifier(<String>{});
      addTearDown(tests.dispose);
      addTearDown(doctors.dispose);
      List<String>? requested;
      final system = catalog!.systems[1];
      await tester.pumpWidget(
        harness(
          SystemResultsView(catalog: catalog, system: system),
          tests: tests,
          doctors: doctors,
          opened: (_) {},
          takeAgain: (ids) async => requested = ids,
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
            tester.element(find.byType(SystemResultsView)),
          ),
          guidance = demoSystemGuidance(l, system)!;
      expect(find.byKey(const ValueKey('system-guidance-1')), findsOneWidget);
      expect(find.text(l.resultUIValidityDemo), findsOneWidget);
      expect(
        find.text(l.resultUILastSample(guidance.lastSample!)),
        findsOneWidget,
      );
      expect(find.textContaining('срок прошёл'), findsNothing);
      expect(
        find.byKey(const ValueKey('system-specialists-1')),
        findsOneWidget,
      );
      final renew = find.byKey(const ValueKey('system-renew-1'));
      await tester.ensureVisible(renew);
      await tester.tap(renew);
      await tester.pumpAndSettle();
      expect(requested, system.results.map((r) => r.id).toList());
      final model = SystemResultsViewModel(system), gate = Completer<void>();
      final pending = model.renew(() => gate.future);
      expect(model.renewing, isTrue);
      gate.completeError(StateError('retry'));
      await pending;
      expect(model.renewFailed, isTrue);
      await model.renew(() async {});
      expect(model.renewFailed, isFalse);
      model.dispose();
      await tester.pumpWidget(
        harness(
          SystemResultsView(catalog: catalog, system: system, readOnly: true),
          tests: tests,
          doctors: doctors,
          opened: (_) {},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('system-renew-1')), findsNothing);
    },
  );
  testWidgets(
    'read-only detail keeps plan actions hidden and constrains the lab snapshot',
    (tester) async {
      final catalog = await tester.runAsync(DemoCatalog.load),
          tests = ValueNotifier(<String>{}),
          doctors = ValueNotifier(<String>{});
      addTearDown(tests.dispose);
      addTearDown(doctors.dispose);
      int? opened;
      final r = catalog!.results.first;
      await tester.pumpWidget(
        harness(
          ResultDetailView(catalog: catalog, result: r, readOnly: true),
          tests: tests,
          doctors: doctors,
          opened: (v) => opened = v,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Добавить к сдаче'), findsNothing);
      expect(find.text('Расшифровывает'), findsNothing);
      await tester.tap(
        find.byKey(ValueKey('result-blank-${r.id}-${r.points.last.visit}')),
      );
      await tester.pumpAndSettle();
      expect(opened, isNull);
      final blank = find.byKey(const Key('result-blank-body'));
      expect(
        find.descendant(of: blank, matching: find.text(r.name)),
        findsOneWidget,
      );
      final other = catalog.results.firstWhere(
        (v) =>
            v.id != r.id && v.points.any((p) => p.visit == r.points.last.visit),
      );
      expect(
        find.descendant(of: blank, matching: find.text(other.name)),
        findsNothing,
      );
      expect(tests.value, isEmpty);
      expect(doctors.value, isEmpty);
    },
  );
}
