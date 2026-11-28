import 'dart:async';
import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/charts/charts.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/presentation/context_chart_data.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../support/memory_preferences_repository.dart';

Widget harness(
  ChartOptions options,
  Widget child, {
  String language = 'ru',
  bool dark = false,
  double scale = 1,
  List<DisplayFeature> features = const [],
}) => ChartOptionsScope(
  model: options,
  child: MaterialApp(
    locale: Locale(language),
    theme: dark ? AppTheme.dark : AppTheme.light,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            displayFeatures: features,
          ),
          child: UnobstructedPane(
            child: SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.all(12), child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);
void main() {
  final a = CalendarDate(2025, 1, 1), b = CalendarDate(2026, 1, 1);
  test(
    'rapid chart choices serialize, survive recreation, and allow retry',
    () async {
      final repo = MemoryPreferencesRepository(),
          settings = SettingsViewModel(
            repository: MemoryPreferencesRepository(),
          );
      final gate = Completer<void>();
      var writes = 0;
      final options = ChartOptions(
        save: (values) async {
          if (writes++ == 0) await gate.future;
          repo.value = repo.value.copyWith(chartVisibility: values);
          return true;
        },
      );
      options.set('layer.med', false);
      options.set('profile.weight', true);
      gate.complete();
      await options.settled;
      final restored = ChartOptions(initial: repo.value.chartVisibility);
      expect(restored.visible('layer.med'), isFalse);
      expect(restored.visible('profile.weight', fallback: false), isTrue);
      await settings.saveChartVisibility(repo.value.chartVisibility);
      expect(settings.preferences.chartVisibility, repo.value.chartVisibility);
      options.dispose();
      restored.dispose();
      settings.dispose();
      var fail = true;
      final retry = ChartOptions(save: (_) async => !fail);
      retry.set('layer.ill', false);
      await retry.settled;
      expect(retry.failed, isTrue);
      fail = false;
      retry.set('layer.ill', false);
      await retry.settled;
      expect(retry.failed, isFalse);
      retry.dispose();
      var attempt = 0;
      final queued = ChartOptions(save: (_) async => ++attempt > 1);
      queued.set('layer.med', false);
      queued.set('layer.ill', false);
      await queued.settled;
      expect(queued.failed, isFalse);
      queued.dispose();
    },
  );
  test('weight chart excludes unknown units, other measurements and comparison values', () {
    HomeMeasurement m(String id, String name, String unit, SourceValue value) =>
        HomeMeasurement(
          id: id,
          profileId: 'p',
          name: name,
          unit: unit,
          value: value,
          date: a,
        );
    final data = profileContextChart(
      measurements: [
        m(
          '1',
          'Вес',
          'кг',
          const SourceValue('82,00', ResultValueKind.numeric),
        ),
        m('2', 'Weight', '', const SourceValue('82', ResultValueKind.numeric)),
        m(
          '3',
          'Glucose',
          'kg',
          const SourceValue('82', ResultValueKind.numeric),
        ),
        m(
          '4',
          'Weight',
          'kg',
          const SourceValue('< 82', ResultValueKind.comparison),
        ),
      ],
    );
    expect(data.weight, hasLength(1));
    expect(data.weight.single.raw, '82,00');
  });
  test('result context keeps source precision and does not plot comparison as a number', () {
    final course = MedicationCourse(
      id: 'm',
      profileId: 'p',
      name: 'Synthetic',
      start: CalendarDate(2024, 1, 1),
      end: a,
    );
    final state = MedicineContextState([course], [a, b]);
    expect(state.prior.single.id, 'm');
    expect(state.onDates[a]!.single.id, 'm');
    expect(state.onDates[b], isEmpty);
    final values = [
      LabResult(
        id: 'x',
        profileId: 'p',
        name: 'Synthetic',
        value: const SourceValue('2,500', ResultValueKind.numeric),
        date: a,
        category: AnalysisCategory.carbohydrate,
        unit: 'mmol/L',
        laboratory: 'Source',
      ),
      LabResult(
        id: 'y',
        profileId: 'p',
        name: 'Synthetic',
        value: const SourceValue('< 4,00', ResultValueKind.comparison),
        date: b,
        category: AnalysisCategory.carbohydrate,
        unit: 'mmol/L',
        laboratory: 'Source',
      ),
    ];
    final period = ReportPeriod(a, b),
        report = HealthReport.build(
          [for (final v in values) RecordEntry(v, 1)],
          'p',
          ReportPeriod(CalendarDate(1900, 1, 1), CalendarDate(2100, 1, 1)),
        );
    final data = localResultContextChart(
      report,
      report.series.firstWhere(
        (s) => s.latest.value.kind == ResultValueKind.numeric,
      ),
      period,
    );
    expect(data.points.single.raw, '2,500');
    expect(data.dates, hasLength(1));
    final comparison = localResultContextChart(
      report,
      report.series.firstWhere(
        (s) => s.latest.value.kind == ResultValueKind.comparison,
      ),
      period,
    );
    expect(comparison.points, isEmpty);
    expect(comparison.dates, hasLength(1));
    expect(data.low, isNull);
    expect(data.high, isNull);
  });
  testWidgets('profile weight before the first lab date stays visible', (
    tester,
  ) async {
    final options = ChartOptions(initial: const {'profile.weight': true});
    addTearDown(options.dispose);
    await tester.pumpWidget(
      harness(
        options,
        ContextChart(
          optionKey: 'profile.weight',
          data: ContextChartData(
            dates: [b],
            weight: [TrendPoint(a, 82, '82,00'), TrendPoint(b, 80, '80,00')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('chart-point-profile.weight-weight-0')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('82,00 kg'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test('unknown illness end remains unknown in chart projection', () {
    final profile = MedicalProfile(
      id: 'p',
      name: 'Synthetic',
      details: ProfileDetails(
        events: [
          ProfileEvent(
            id: 'e',
            kind: ProfileEventKind.illness,
            name: 'Synthetic illness',
            start: a,
          ),
        ],
      ),
    );
    final chart = profileContextChart(profile: profile, dates: [b]);
    expect(chart.events.single.start, a);
    expect(chart.events.single.end, isNull);
  });
  for (final language in ['ru', 'en']) {
    testWidgets(
      'chart layers, raw selection and resize preserve state $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final options = ChartOptions(initial: const {'result.test': true});
        addTearDown(options.dispose);
        final data = ContextChartData(
          dates: [a, b],
          points: [TrendPoint(a, 2.5, '2,500'), TrendPoint(b, 4, '4,00')],
          low: 2,
          high: 3,
          unit: 'mmol/L',
          events: [
            ContextEvent(
              id: 'old-course',
              name: 'Synthetic course',
              start: CalendarDate(2024, 1, 1),
              kind: ContextKind.medication,
            ),
            ContextEvent(
              id: 'ill',
              name: 'Synthetic illness',
              start: a,
              end: a,
              kind: ContextKind.illness,
            ),
          ],
          weight: [TrendPoint(a, 80, '80,00')],
        );
        final child = ContextChart(
          data: data,
          optionKey: 'result.test',
          layers: true,
        );
        await tester.pumpWidget(harness(options, child, language: language));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('chart-point-result.test-main-0')),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('2,500 mmol/L'), findsOneWidget);
        await tester.tap(
          find.text(language == 'ru' ? 'Препараты' : 'Medicines'),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('chart-event-old-course')),
          findsNothing,
        );
        for (final size in [
          const Size(844, 390),
          const Size(900, 840),
          const Size(320, 640),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(options.visible('layer.med'), isFalse);
          expect(find.textContaining('2,500 mmol/L'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(
          harness(
            options,
            child,
            language: language,
            dark: true,
            scale: 2,
            features: [
              const DisplayFeature(
                bounds: Rect.fromLTWH(150, 0, 20, 640),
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
}
