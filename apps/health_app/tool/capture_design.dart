// Explicit visual comparison utility; not part of the default test suite.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';
import 'package:health_app/app/health_app.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/features/history/history.dart';
import 'package:health_app/features/results/results.dart';
import 'package:health_app/presentation/reference_widgets.dart';
import 'package:health_app/data/catalog/visit_checklist_repository.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:health_app/presentation/reference_labels.dart';

import '../test/support/memory_preferences_repository.dart';

void main() {
  for (final captureWidth in [390.0, 480.0, 900.0]) {
    for (final entry in [
      ('summary', '/'),
      ('labs', '/labs'),
      ('doctors', '/doctors'),
      ('files', '/results'),
      ('profile', '/profile'),
      ('settings', '/settings'),
      ('sharing', '/sharing'),
      ('history', '/history'),
      ('result-context', '/'),
      ('profile-medication-chart', '/profile'),
      ('profile-weight-chart', '/profile'),
      ('profile-illness-chart', '/profile'),
      ('profile-hospitalization-chart', '/profile'),
      ('doctor-checklist', '/doctors'),
      ('history-dark', '/history'),
      ('history-landscape', '/history'),
      ('history-events', '/history'),
      ('settings-menu', '/settings'),
      ('settings-dark-menu', '/settings'),
      ('introduction', '/'),
      ('introduction-dark', '/'),
      ('rail-dark', '/doctors'),
      ('profile-base', '/profile'),
      ('profile-medication', '/profile'),
      ('profile-weight', '/profile'),
      ('profile-illness', '/profile'),
      ('profile-hospitalization', '/profile'),
      ('profile-allergy', '/profile'),
      ('profile-history', '/profile'),
      ('profile-lifestyle', '/profile'),
      ('profile-complaints', '/profile'),
      ('upload', '/results'),
      ('event-entry', '/results'),
      ('event-review', '/results'),
      ('diary', '/profile'),
      ('share-options', '/sharing'),
    ]) {
      testWidgets('capture ${entry.$1} $captureWidth', (tester) async {
        debugDisableShadows = false;
        addTearDown(() => debugDisableShadows = true);
        tester.view.physicalSize = entry.$1.contains('landscape')
            ? const ui.Size(844, 390)
            : entry.$1.startsWith('rail')
            ? const ui.Size(900, 840)
            : ui.Size(captureWidth, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final catalog = await tester.runAsync(() async {
          final font = FontLoader('packages/design_system/Manrope')
            ..addFont(
              rootBundle.load(
                'packages/design_system/assets/fonts/Manrope.ttf',
              ),
            );
          await font.load();
          final icons = FontLoader(
            Icons.add.fontPackage == null
                ? Icons.add.fontFamily!
                : 'packages/${Icons.add.fontPackage}/${Icons.add.fontFamily}',
          )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
          await icons.load();
          await loadVisitChecklists();
          return DemoCatalog.load();
        });
        final repo = MemoryPreferencesRepository()
          ..value = AppPreferences(
            introductionCompleted: !entry.$1.startsWith('introduction'),
            language: AppLanguage.ru,
            themeMode: entry.$1.contains('dark')
                ? AppThemeMode.dark
                : AppThemeMode.light,
          );
        final settings = SettingsViewModel(repository: repo);
        await settings.load();
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: HealthApp(
              settings: settings,
              catalog: catalog!,
              initialLocation: entry.$2,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 150));
        });
        await tester.pumpAndSettle();
        if ((entry.$1 == 'labs' ||
                entry.$1 == 'doctors' ||
                entry.$1 == 'doctor-checklist') &&
            find.byTooltip('Закрыть').evaluate().isNotEmpty) {
          await tester.tap(find.byTooltip('Закрыть').last);
          await tester.pumpAndSettle();
        }
        if (entry.$1.startsWith('profile-')) {
          final index = {
            'base': 1,
            'medication': 2,
            'weight': 3,
            'illness': 4,
            'hospitalization': 5,
            'allergy': 6,
            'history': 7,
            'lifestyle': 8,
            'complaints': 0,
          }[entry.$1.substring(8).replaceAll('-chart', '')]!;
          final field = find.text(
            profileTitle(tester.element(find.text('Профиль').first), index),
          );
          await tester.ensureVisible(field);
          await tester.tap(field);
          await tester.pumpAndSettle();
        }
        if (entry.$1.endsWith('-chart')) {
          final kind = entry.$1.substring(8).replaceAll('-chart', '');
          final toggle = find.byKey(ValueKey('chart-toggle-profile.$kind'));
          await tester.ensureVisible(toggle);
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          await tester.ensureVisible(toggle);
          await tester.pumpAndSettle();
        }
        if (entry.$1 == 'result-context') {
          final result = catalog.results.firstWhere(
            (r) => r.name.toLowerCase().startsWith('глюкоза'),
          );
          showResultDetails(
            tester.element(find.byType(DemoPage).first),
            catalog,
            result,
          );
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(ValueKey('chart-toggle-result.${result.id}')),
          );
          await tester.pumpAndSettle();
        }
        if (entry.$1 == 'doctor-checklist') {
          final button = find.text('Какие анализы взять →').first;
          await tester.ensureVisible(button);
          await tester.tap(button);
          await tester.pump(const Duration(milliseconds: 300));
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          });
          await tester.pumpAndSettle();
        }
        if (entry.$1 == 'upload') {
          final button = find.text('Добавить анализ').last;
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
        if (entry.$1.startsWith('event-')) {
          await tester.tap(find.text('Добавить событие'));
          await tester.pumpAndSettle();
          if (entry.$1 == 'event-review') {
            await tester.enterText(
              find.byKey(const Key('event-story')),
              'С 10.11.2026 болел ОРВИ, с 11.11.2026 принимал витамин D.',
            );
            await tester.tap(find.text('Проверить записи'));
            await tester.pumpAndSettle();
          }
        }
        if (entry.$1 == 'diary') {
          await tester.tap(find.text('Дневник измерений'));
          await tester.pumpAndSettle();
        }
        if (entry.$1 == 'share-options') {
          await tester.tap(find.text('Какие данные открыть'));
          await tester.pumpAndSettle();
        }
        if (entry.$1 == 'history') {
          final viewer = tester.widget<AnalysisHistoryView>(
            find.byType(AnalysisHistoryView),
          );
          final l = AppLocalizations.of(
            tester.element(find.byType(AnalysisHistoryView)),
          );
          final html = historyDocument(viewer.model, l);
          await tester.runAsync(
            () =>
                File('/private/tmp/analyses-history-print.html')
                    .writeAsString(html),
          );
        }
        if (entry.$1 == 'history-events') {
          await tester.tap(find.byKey(const Key('history-events-toggle')));
          await tester.pumpAndSettle();
        }
        if (entry.$1.endsWith('menu')) {
          await tester.tap(find.byKey(const Key('appearance-fold')));
          await tester.pumpAndSettle();
          final field = find.byType(AppSelect<AppThemeMode>);
          await tester.ensureVisible(field);
          await tester.pumpAndSettle();
          await tester.tap(field);
          await tester.pumpAndSettle();
        }
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '/private/tmp/analyses-native-${entry.$1}-${captureWidth.toInt()}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
        expect(tester.takeException(), isNull);
      });
    }
  }
}
