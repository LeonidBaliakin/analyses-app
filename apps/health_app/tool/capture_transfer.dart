// Visual evidence for the remaining HTML transfer; explicitly invoked utility.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:design_system/design_system.dart';
import 'package:health_app/app/health_app.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/features/results/results.dart';
import 'package:health_app/features/sharing/sharing.dart';
import 'package:health_app/features/capture/capture.dart';
import 'package:health_app/data/processing/demo_upload_context_repository.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:health_app/presentation/reference_widgets.dart';

import '../test/support/memory_preferences_repository.dart';

void main() {
  for (final width in [390.0, 480.0, 900.0]) {
    for (final entry in [
      'system',
      'explanation',
      'result-history',
      'summary-choices',
      'upload-context',
      'access-outgoing',
      'access-incoming',
      'shared-preview',
      'share-custom',
    ]) {
      testWidgets('transfer capture $entry $width', (tester) async {
        debugDisableShadows = false;
        addTearDown(() => debugDisableShadows = true);
        tester.view.physicalSize = ui.Size(width, 844);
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
          // Widget tests lack the generic monospace fallback of native platforms.
          final monoFile = File('/System/Library/Fonts/SFNSMono.ttf');
          final mono = FontLoader('monospace');
          if (await monoFile.exists()) {
            mono.addFont(
              Future.value(ByteData.sublistView(await monoFile.readAsBytes())),
            );
          } else {
            mono.addFont(
              rootBundle.load(
                'packages/design_system/assets/fonts/Manrope.ttf',
              ),
            );
          }
          await mono.load();
          final icons = FontLoader(
            Icons.add.fontPackage == null
                ? Icons.add.fontFamily!
                : 'packages/${Icons.add.fontPackage}/${Icons.add.fontFamily}',
          )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
          await icons.load();
          return DemoCatalog.load();
        });
        final repo = MemoryPreferencesRepository()
          ..value = const AppPreferences(
            introductionCompleted: true,
            language: AppLanguage.ru,
            themeMode: AppThemeMode.light,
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
              initialLocation: entry == 'share-custom' ? '/sharing' : '/',
            ),
          ),
        );
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(DemoPage).first);
        final result = catalog.result('0-1');
        if (entry == 'system') {
          showSystemResults(context, catalog, catalog.systems.first);
        }
        if (entry == 'explanation' || entry == 'result-history') {
          showResultDetails(context, catalog, result);
          await tester.pumpAndSettle();
          if (entry == 'explanation') {
            final button = find.byKey(ValueKey('result-explain-${result.id}'));
            await tester.ensureVisible(button);
            await tester.tap(button);
          }
        }
        if (entry == 'summary-choices') {
          final button = find.byKey(const Key('choose-systems'));
          await tester.ensureVisible(button);
          await tester.tap(button);
        }
        if (entry == 'upload-context') {
          final vm = UploadContextViewModel(
            draft: UploadContextDraft(
              id: 'synthetic-capture',
              profileId: 'synthetic',
              selectionId: 'synthetic',
            ),
            newId: () => 'capture',
            isDemo: true,
            repository: DemoUploadContextRepository(),
          );
          showUploadContext(context, model: vm);
        }
        if (entry.startsWith('access-')) {
          final model = SharingViewModel();
          addTearDown(model.dispose);
          showReferenceSheet(
            context,
            entry == 'access-outgoing' ? 'Доступ к моим' : 'Доступно мне',
            DemoAccessList(
              model: model,
              incoming: entry == 'access-incoming',
              onOpen: (_) {},
            ),
          );
        }
        if (entry == 'shared-preview') {
          final model = SharingViewModel();
          addTearDown(model.dispose);
          final data = demoHistoryData(context, catalog);
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(
              builder: (_) => ReadOnlySharedPage(
                data: model.preview(data),
                period: model.previewPeriod(data),
                today: model.today,
                subject: 'Как увидит специалист',
              ),
            ),
          );
        }
        if (entry == 'share-custom') {
          await tester.tap(find.byKey(const PageStorageKey('share-options')));
          await tester.pumpAndSettle();
          final select = find.byType(AppSelect<int>);
          await tester.ensureVisible(select);
          await tester.tap(select);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Выбрать даты').last);
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, '2026-01-01');
          await tester.enterText(find.byType(TextField).last, '2026-11-28');
        }
        await tester.pumpAndSettle();
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '/private/tmp/analyses-transfer-$entry-${width.toInt()}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
        expect(tester.takeException(), isNull);
      });
    }
  }
}
