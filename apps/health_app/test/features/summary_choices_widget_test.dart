import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/summary/summary.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:material_ui/material_ui.dart';

Widget harness(
  DemoCatalog catalog, {
  required String language,
  Set<int>? initialVisible,
  Future<bool> Function(Set<int>)? save,
  ValueChanged<String>? open,
  double scale = 1,
  List<DisplayFeature> features = const [],
  bool dark = false,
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
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(scale), displayFeatures: features),
    child: UnobstructedPane(child: child!),
  ),
  home: Scaffold(
    body: SummaryPage(
      catalog: catalog,
      onOpenHistory: () {},
      initialVisibleSystems: initialVisible,
      saveVisibleSystems: save,
      onOpenSearchResult: open,
    ),
  ),
);

void main() {
  for (final language in ['ru', 'en']) {
    testWidgets(
      'system presets survive resize and save explicit empty selection $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final catalog = await tester.runAsync(DemoCatalog.load);
        Set<int>? stored;
        await tester.pumpWidget(
          harness(
            catalog!,
            language: language,
            save: (ids) async {
              stored = ids;
              return true;
            },
          ),
        );
        await tester.pumpAndSettle();
        final choose = find.byKey(const Key('choose-systems'));
        await tester.ensureVisible(choose);
        await tester.tap(choose);
        await tester.pumpAndSettle();
        final firstChoice = find.byKey(const ValueKey('summary-choice-1'));
        final secondChoice = find.byKey(const ValueKey('summary-choice-4'));
        final thirdChoice = find.byKey(const ValueKey('summary-choice-12'));
        expect(
          tester.getTopLeft(firstChoice).dy,
          tester.getTopLeft(secondChoice).dy,
        );
        expect(
          tester.getTopLeft(secondChoice).dx,
          greaterThan(tester.getTopLeft(firstChoice).dx),
        );
        expect(
          tester.getTopLeft(thirdChoice).dy,
          greaterThan(tester.getTopLeft(firstChoice).dy),
        );
        final done = find.byKey(const Key('summary-picker-done'));
        expect(tester.getBottomLeft(done).dy, lessThanOrEqualTo(844));
        await tester.tap(find.byKey(const ValueKey('summary-preset-withData')));
        await tester.pumpAndSettle();
        expect(stored, {
          for (final s in catalog.systems)
            if (s.results.isNotEmpty) s.id,
        });
        final selectedBeforeToggle = stored!.contains(1);
        await tester.ensureVisible(firstChoice);
        await tester.tap(firstChoice);
        await tester.pumpAndSettle();
        expect(stored!.contains(1), !selectedBeforeToggle);
        expect(
          tester.widget<Semantics>(firstChoice).properties.selected,
          !selectedBeforeToggle,
        );
        tester.view.physicalSize = const Size(900, 840);
        await tester.pumpAndSettle();
        final allChoice = tester.widget<Semantics>(
          find.byKey(const ValueKey('summary-choice-0')),
        );
        expect(allChoice.properties.selected, stored!.contains(0));
        final footerBeforeScroll = tester.getTopLeft(done);
        await tester.drag(
          find.byType(SingleChildScrollView).last,
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(done), footerBeforeScroll);
        await tester.ensureVisible(
          find.byKey(const ValueKey('summary-preset-none')),
        );
        await tester.tap(find.byKey(const ValueKey('summary-preset-none')));
        await tester.pumpAndSettle();
        expect(stored, isEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        tester.view.physicalSize = const Size(320, 640);
        await tester.pumpWidget(
          harness(
            catalog,
            language: language,
            initialVisible: stored,
            dark: true,
            scale: 2,
            features: const [
              DisplayFeature(
                bounds: Rect.fromLTWH(150, 0, 20, 640),
                type: DisplayFeatureType.hinge,
                state: DisplayFeatureState.postureHalfOpened,
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ColorTile), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(choose);
        await tester.tap(choose);
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(firstChoice).dx,
          tester.getTopLeft(secondChoice).dx,
        );
        expect(
          tester.getTopLeft(secondChoice).dy,
          greaterThan(tester.getBottomLeft(firstChoice).dy),
        );
        expect(
          tester.widget<Semantics>(firstChoice).properties.selected,
          isFalse,
        );
        expect(tester.getBottomLeft(done).dy, lessThanOrEqualTo(640));
        expect(tester.takeException(), isNull);
        await tester.tap(done);
        await tester.pumpAndSettle();
        expect(firstChoice, findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      'synonym search highlights a source name and opens its indicator $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final catalog = await tester.runAsync(DemoCatalog.load);
        String? opened;
        await tester.pumpWidget(
          harness(catalog!, language: language, open: (id) => opened = id),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('system-search')), 'сахар');
        await tester.pumpAndSettle();
        expect(find.byType(ColorTile), findsOneWidget);
        final match = find.byType(ColorTile);
        await tester.ensureVisible(match);
        await tester.tap(match);
        await tester.pumpAndSettle();
        expect(catalog.result(opened!).name.toLowerCase(), contains('глюкоза'));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
