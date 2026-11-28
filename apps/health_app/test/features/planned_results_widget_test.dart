import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/device_access/device_access.dart';
import 'package:health_app/features/directory/directory.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:health_app/presentation/planned_results.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_directory/provider_directory.dart';

import '../support/fake_device_access.dart';

Widget harness({
  required DeviceAccessViewModel device,
  required DirectoryViewModel directory,
  required ValueNotifier<List<String>> plans,
  bool doctors = false,
  double scale = 1,
  List<DisplayFeature> features = const [],
}) => DeviceAccessScope(
  model: device,
  child: MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('ru'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    builder: (context, child) => PlannedResultsScope(
      notifier: plans,
      items: (context, isDoctors) => [
        for (final id in plans.value)
          PlannedResult(
            id: id,
            label: 'Исходное название $id',
            onRemove: () =>
                plans.value = plans.value.where((v) => v != id).toList(),
            onFind: isDoctors
                ? () => directory.setQuery(
                    'Явно выбранная специальность',
                    doctors: true,
                  )
                : null,
          ),
      ],
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          displayFeatures: features,
        ),
        child: UnobstructedPane(child: child!),
      ),
    ),
    home: Scaffold(
      body: DirectoryPage(
        model: directory,
        doctors: doctors,
        requestLocationOnOpen: false,
      ),
    ),
  ),
);
void main() {
  for (final doctors in [false, true]) {
    testWidgets(
      'retained planned indicators are separate from catalog IDs; find and remove work, doctors=$doctors',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final device = DeviceAccessViewModel(gateway: FakeDeviceAccess()),
            directory = DirectoryViewModel(catalog: bundledDirectory()),
            plans = ValueNotifier(['raw-1', 'raw-2']);
        addTearDown(device.dispose);
        addTearDown(directory.dispose);
        addTearDown(plans.dispose);
        if (doctors) {
          directory.selectSpecialty('specialty.surgery');
        } else {
          directory.toggleTest('test.ferritin');
        }
        await tester.pumpWidget(
          harness(
            device: device,
            directory: directory,
            plans: plans,
            doctors: doctors,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<StatusPill>(find.byType(StatusPill))
              .any((w) => w.label == '3'),
          isTrue,
        );
        await tester.tap(
          find.byKey(
            PageStorageKey(
              doctors
                  ? 'directory-specialty-selection'
                  : 'directory-test-selection',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Исходное название raw-1'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('planned-result-raw-2')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('planned-find-raw-2')));
        await tester.pumpAndSettle();
        expect(
          doctors ? directory.doctorQuery : directory.labQuery,
          doctors ? 'Явно выбранная специальность' : 'Исходное название raw-2',
        );
        expect(doctors ? directory.specialtyIds : directory.testIds, {
          doctors ? 'specialty.surgery' : 'test.ferritin',
        });
        await tester.tap(find.byKey(const ValueKey('planned-remove-raw-1')));
        await tester.pumpAndSettle();
        expect(plans.value, ['raw-2']);
        expect(find.text('Исходное название raw-1'), findsNothing);
        tester.view.physicalSize = const Size(900, 840);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('planned-result-raw-2')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        tester.view.physicalSize = const Size(320, 640);
        await tester.pumpWidget(
          harness(
            device: device,
            directory: directory,
            plans: plans,
            doctors: doctors,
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
        expect(plans.value, ['raw-2']);
      },
    );
  }
  testWidgets(
    'catalog selection save failure is visible and retry retains the choice',
    (tester) async {
      final device = DeviceAccessViewModel(gateway: FakeDeviceAccess()),
          directory = DirectoryViewModel(catalog: bundledDirectory()),
          plans = ValueNotifier(<String>[]);
      addTearDown(device.dispose);
      addTearDown(directory.dispose);
      addTearDown(plans.dispose);
      var fail = true;
      directory.bindSelectionPersistence((_, _) async => !fail);
      directory.toggleTest('test.ferritin');
      await directory.selectionsSettled;
      await tester.pumpWidget(
        harness(device: device, directory: directory, plans: plans),
      );
      await tester.pumpAndSettle();
      final retry = find.byKey(const Key('directory-retry-selection'));
      expect(retry, findsOneWidget);
      expect(directory.testIds, contains('test.ferritin'));
      fail = false;
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await directory.selectionsSettled;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('directory-retry-selection')), findsNothing);
      expect(directory.testIds, contains('test.ferritin'));
    },
  );
}
