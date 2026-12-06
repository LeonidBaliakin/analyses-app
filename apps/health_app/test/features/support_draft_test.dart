import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _DraftStore implements SupportDraftStore {
  final drafts = <String, SupportDraft>{};
  bool fail = false;

  @override
  Future<SupportDraft?> read(String key) async => drafts[key];

  @override
  Future<void> save(String key, SupportDraft draft) async {
    if (fail) throw StateError('Synthetic preference failure');
    drafts[key] = draft;
  }
}

void main() {
  testWidgets(
    'support keeps the draft across reopen and separates type and mode',
    (tester) async {
      final store = _DraftStore();
      final launcher = GlobalKey();
      Future<void> launch() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SizedBox(key: launcher)),
          ),
        );
      }

      Future<void> open(bool example, SupportRequest request) async {
        showSupportDraft(
          launcher.currentContext!,
          example: example,
          storage: store,
          request: request,
          replyEmail: 'synthetic@example.invalid',
        );
        await tester.pumpAndSettle();
      }

      final field = find.byKey(const Key('support-message'));
      final save = find.widgetWithText(FilledButton, 'Save draft');
      final messageLabel = find.textContaining('Message');
      final messageFieldLabel = find.bySemanticsLabel('Message');
      SemanticsHandle? semantics;
      Future<void> submit() async {
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
      }

      Future<void> close() async {
        Navigator.of(launcher.currentContext!, rootNavigator: true).pop();
        await tester.pumpAndSettle();
      }

      await launch();
      const cases = [
        (false, SupportRequest.general, 'local general'),
        (false, SupportRequest.measurement, 'local measurement'),
        (false, SupportRequest.deleteData, 'local deletion'),
        (true, SupportRequest.general, 'sample general'),
        (true, SupportRequest.measurement, 'sample measurement'),
        (true, SupportRequest.deleteData, 'sample deletion'),
      ];
      for (final (example, request, marker) in cases) {
        await open(example, request);
        await tester.ensureVisible(field);
        expect(
          tester.widget<TextFormField>(field).controller!.text,
          request == SupportRequest.deleteData
              ? 'Please delete all my data and tell me the outcome.'
              : isEmpty,
        );
        expect(messageLabel, findsOneWidget);
        semantics ??= tester.ensureSemantics();
        expect(messageFieldLabel, findsOneWidget);
        expect(
          tester.getTopLeft(messageLabel).dy,
          lessThan(tester.getTopLeft(field).dy),
        );
        expect(
          tester.getTopLeft(save).dx,
          lessThanOrEqualTo(tester.getTopLeft(field).dx),
        );
        await tester.enterText(field, marker);
        if (marker == 'local general') {
          store.fail = true;
          await submit();
          expect(store.drafts, isEmpty);
          expect(tester.widget<TextFormField>(field).controller!.text, marker);
          store.fail = false;
        }
        await submit();
        await close();
      }
      await tester.pumpWidget(const SizedBox());
      await launch();
      for (final (example, request, marker) in cases) {
        await open(example, request);
        expect(tester.widget<TextFormField>(field).controller!.text, marker);
        await close();
      }
      expect(store.drafts, hasLength(6));
      semantics?.dispose();
    },
  );
}
