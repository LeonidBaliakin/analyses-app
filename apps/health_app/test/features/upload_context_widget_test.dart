import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/capture/capture.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'upload_context_view_model_test.dart';

Widget harness(
  UploadContextViewModel model, {
  String language = 'ru',
  bool dark = false,
  double scale = 1,
  List<DisplayFeature> features = const [],
  WidgetBuilder? contentBuilder,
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
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          displayFeatures: features,
        ),
        child: UnobstructedPane(
          child: contentBuilder == null
              ? SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: UploadContextForm(model: model),
                  ),
                )
              : Builder(builder: contentBuilder),
        ),
      ),
    ),
  ),
);

class SaveTrackingContexts extends MemoryContexts {
  int saveAttempts = 0;
  @override
  Future<UploadContextDraft> saveUploadContext(
    UploadContextDraft draft,
    int expectedRevision,
  ) {
    saveAttempts++;
    return super.saveUploadContext(draft, expectedRevision);
  }
}

Widget sheetHarness(UploadContextViewModel model, VoidCallback onClosed) =>
    harness(
      model,
      language: 'en',
      contentBuilder: (context) => TextButton(
        key: const Key('open-upload-context-sheet'),
        onPressed: () async {
          await showUploadContext(context, model: model, disposeOnClose: false);
          onClosed();
        },
        child: const Text('Open synthetic context'),
      ),
    );

void main() {
  testWidgets(
    'failed draft saves keep the sheet and raw input until a close retry persists',
    (tester) async {
      final repository = SaveTrackingContexts()..failSave = true,
          model = UploadContextViewModel(
            draft: UploadContextDraft(
              id: 'draft',
              profileId: 'p',
              selectionId: 'original',
            ),
            newId: () => 'operation',
            repository: repository,
          );
      var closed = 0;
      addTearDown(model.dispose);
      await tester.pumpWidget(sheetHarness(model, () => closed++));
      await tester.tap(find.byKey(const Key('open-upload-context-sheet')));
      await tester.pumpAndSettle();
      final input = find.byKey(const ValueKey('upload-context-sampleDate'));
      await tester.enterText(input, '2026-');
      await tester.pumpAndSettle();
      await model.settled;
      expect(model.saveFailed, isTrue);
      expect(repository.drafts, isEmpty);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(closed, 0);
      expect(find.byType(UploadContextForm), findsOneWidget);
      expect(tester.widget<TextField>(input).controller!.text, '2026-');
      final failedAttempts = repository.saveAttempts;
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(repository.saveAttempts, greaterThan(failedAttempts));
      expect(closed, 0);
      expect(tester.widget<TextField>(input).controller!.text, '2026-');
      repository.failSave = false;
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(closed, 1);
      expect(find.byType(UploadContextForm), findsNothing);
      expect(
        (await repository.readUploadContext(
          'p',
          'draft',
        ))![UploadContextField.sampleDate],
        '2026-',
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('confirmed context closes without another draft write', (
    tester,
  ) async {
    final repository = SaveTrackingContexts()..failSave = true,
        draft = UploadContextDraft(
          id: 'confirmed',
          profileId: 'p',
          selectionId: 'original',
          revision: 1,
          confirmed: true,
        );
    repository.drafts['p:confirmed'] = draft;
    final model = UploadContextViewModel(
      draft: draft,
      newId: () => 'operation',
      repository: repository,
    );
    var closed = 0;
    addTearDown(model.dispose);
    await tester.pumpWidget(sheetHarness(model, () => closed++));
    await tester.tap(find.byKey(const Key('open-upload-context-sheet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(closed, 1);
    expect(repository.saveAttempts, 0);
    expect(find.byType(UploadContextForm), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'custom reason can be added with keyboard while the button is below the viewport',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = MemoryContexts(),
          model = UploadContextViewModel(
            draft: UploadContextDraft(
              id: 'draft',
              profileId: 'p',
              selectionId: 'original',
            ),
            newId: () => 'operation',
            repository: repository,
          );
      addTearDown(model.dispose);
      await model.load();
      await tester.pumpWidget(harness(model));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('visit-reason-custom')));
      await tester.enterText(
        find.byKey(const Key('visit-reason-custom')),
        'Synthetic keyboard reason',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await model.settled;
      expect(
        model.draft[UploadContextField.reason],
        'Synthetic keyboard reason',
      );
      expect(await repository.visitReasons('p'), ['Synthetic keyboard reason']);
      expect(tester.takeException(), isNull);
    },
  );
  for (final language in ['ru', 'en']) {
    testWidgets(
      'context raw draft survives rotation, hinge, large text and reason addition $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = MemoryContexts(),
            model = UploadContextViewModel(
              draft: UploadContextDraft(
                id: 'draft',
                profileId: 'p',
                selectionId: 'original',
              ),
              newId: () => 'operation',
              repository: repository,
            );
        addTearDown(model.dispose);
        await model.load();
        await tester.pumpWidget(harness(model, language: language));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('upload-context-sampleDate')),
          '2026-',
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('visit-reason-custom')),
        );
        await tester.enterText(
          find.byKey(const Key('visit-reason-custom')),
          'Synthetic retreat in March',
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('visit-reason-add')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<OutlinedButton>(find.byKey(const Key('visit-reason-add')))
              .onPressed,
          isNotNull,
        );
        await tester.tap(find.byKey(const Key('visit-reason-add')));
        await tester.pumpAndSettle();
        expect(
          model.draft[UploadContextField.reason],
          'Synthetic retreat in March',
        );
        for (final size in [
          const Size(320, 640),
          const Size(844, 390),
          const Size(900, 840),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(model.draft[UploadContextField.sampleDate], '2026-');
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(
          harness(
            model,
            language: language,
            dark: true,
            scale: 2,
            features: [
              const DisplayFeature(
                bounds: Rect.fromLTWH(440, 0, 20, 840),
                type: DisplayFeatureType.hinge,
                state: DisplayFeatureState.postureHalfOpened,
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(model.draft[UploadContextField.sampleDate], '2026-');
        expect(tester.takeException(), isNull);
        await model.settled;
        expect(
          (await repository.readUploadContext(
            'p',
            'draft',
          ))![UploadContextField.sampleDate],
          '2026-',
        );
      },
    );
  }
}
