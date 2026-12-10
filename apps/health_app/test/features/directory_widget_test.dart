import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/features/device_access/device_access.dart';
import 'package:health_app/features/directory/directory.dart';
import 'package:health_app/features/directory/src/demo_appointment_view.dart';
import 'package:health_app/features/directory/src/demo_appointments.dart';
import 'package:health_app/l10n/generated/app_localizations.dart';
import 'package:health_app/presentation/reference_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider_directory/provider_directory.dart';

import '../support/fake_device_access.dart';

Widget harness(
  DeviceAccessViewModel device,
  DirectoryViewModel directory, {
  String language = 'en',
  bool dark = false,
  bool doctors = false,
  bool demoLabs = false,
  bool demoAppointments = false,
  bool requestLocationOnOpen = true,
}) => DeviceAccessScope(
  model: device,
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
      body: DirectoryPage(
        model: directory,
        doctors: doctors,
        demoLabs: demoLabs,
        demoAppointments: demoAppointments,
        requestLocationOnOpen: requestLocationOnOpen,
      ),
    ),
  ),
);

void main() {
  for (final language in ['ru', 'en']) {
    testWidgets(
      'doctor specialty selection uses dictionary IDs and survives resize, $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
        final directory = DirectoryViewModel(catalog: bundledDirectory());
        addTearDown(device.dispose);
        addTearDown(directory.dispose);
        await device.setManualLocation('Synthetic confirmed address');
        await tester.pumpWidget(
          harness(device, directory, language: language, doctors: true),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('directory-filters')));
        await tester.pumpAndSettle();
        final label = language == 'ru'
            ? 'Все специальности'
            : 'All specialties';
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(language == 'ru' ? 'Хирург' : 'Surgeon'));
        await tester.pumpAndSettle();
        expect(directory.specialtyId, 'specialty.surgery');
        expect(directory.hits(doctors: true), hasLength(3));
        expect(find.text('Митин Андрей Викторович'), findsNWidgets(3));
        tester.view.physicalSize = const Size(1024, 768);
        await tester.pumpAndSettle();
        expect(directory.specialtyId, 'specialty.surgery');
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'confirmed panel details expose composition and unknown source methods',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
      final directory = DirectoryViewModel(catalog: bundledDirectory());
      addTearDown(device.dispose);
      addTearDown(directory.dispose);
      await device.setManualLocation('Synthetic confirmed address');
      directory.selectCity(DirectoryCity.voronezh);
      directory.toggleTest('test.sova.coagulation');
      await tester.pumpWidget(harness(device, directory, language: 'ru'));
      await tester.pumpAndSettle();
      final details = find.text('Состав, материал и метод').first;
      await tester.ensureVisible(details);
      await tester.tap(details);
      await tester.pumpAndSettle();
      expect(find.textContaining('Фибриноген'), findsWidgets);
      expect(find.text('Метод: Не уточнён источником'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final restored in [false, true]) {
    testWidgets(
      'confirmed ${restored ? 'saved' : 'typed'} address determines distances without selecting a suggestion',
      (tester) async {
        const address = 'Воронеж, Никитинская улица 52';
        final lookup = FakeAddressLookup()
          ..suggestions = [
            const DeviceLocation(
              address: address,
              coordinates: DeviceCoordinates(51.663161383652, 39.189740436175),
              level: AddressLevel.building,
            ),
          ];
        final storage = MemoryLocationRepository()
          ..saved = const DeviceLocation(address: address);
        final device = DeviceAccessViewModel(
          gateway: FakeDeviceAccess()..locationIssue = AccessIssue.denied,
          addressLookup: lookup,
          locationRepository: storage,
        );
        final directory = DirectoryViewModel(catalog: bundledDirectory());
        addTearDown(device.dispose);
        addTearDown(directory.dispose);
        if (restored) {
          await device.restoreLocation();
        } else {
          await device.setManualLocation(
            'Previous address',
            suggestion: const DeviceLocation(
              address: 'Previous address',
              coordinates: DeviceCoordinates(59.93, 30.33),
            ),
          );
        }
        await tester.pumpWidget(harness(device, directory));
        await tester.pumpAndSettle();
        if (restored) {
          await tester.tap(find.byKey(const Key('confirm-location')));
        } else {
          await tester.tap(find.byKey(const Key('choose-directory-location')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const Key('manual-location')),
            address,
          );
          await tester.ensureVisible(
            find.byKey(const Key('apply-manual-location')),
          );
          await tester.tap(find.byKey(const Key('apply-manual-location')));
        }
        await tester.pumpAndSettle();
        expect(directory.hits(doctors: false).first.distanceMeters, 0);
        expect(directory.city, DirectoryCity.voronezh);
        expect(
          directory.hits(doctors: false).first.branch.id,
          'sova-nikitinskaya',
        );
        expect(directory.hits(doctors: false).first.distanceMeters, 0);
        expect(find.textContaining('0 m straight-line'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final language in ['ru', 'en']) {
    testWidgets(
      'a different geocoded address needs visible confirmation, $language',
      (tester) async {
        tester.view.physicalSize = language == 'ru'
            ? const Size(390, 844)
            : const Size(1024, 768);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const address = 'Воронеж, Никитинская улица 52';
        final lookup = FakeAddressLookup()
          ..suggestions = [
            const DeviceLocation(
              address: address,
              coordinates: DeviceCoordinates(51.663161383652, 39.189740436175),
            ),
          ];
        final device = DeviceAccessViewModel(
          gateway: FakeDeviceAccess()..locationIssue = AccessIssue.denied,
          addressLookup: lookup,
        );
        final directory = DirectoryViewModel(catalog: bundledDirectory());
        addTearDown(device.dispose);
        addTearDown(directory.dispose);
        await tester.pumpWidget(
          harness(
            device,
            directory,
            language: language,
            dark: language == 'ru',
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('manual-location')),
          'Воронеж, улица Никитинская, 52',
        );
        await tester.ensureVisible(
          find.byKey(const Key('apply-manual-location')),
        );
        await tester.tap(find.byKey(const Key('apply-manual-location')));
        await tester.pumpAndSettle();
        expect(device.locationConfirmed, isFalse);
        expect(find.byKey(const Key('location-candidate')), findsOneWidget);
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('manual-location')))
              .decoration!
              .errorText,
          isNull,
        );
        await tester.ensureVisible(find.byKey(const Key('confirm-location')));
        await tester.tap(find.byKey(const Key('confirm-location')));
        await tester.pumpAndSettle();
        expect(directory.city, DirectoryCity.voronezh);
        expect(directory.hits(doctors: false).first.distanceMeters, 0);
        expect(find.byKey(const Key('manual-location')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('one test type selects provider synonyms in both UI languages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
    final directory = DirectoryViewModel(catalog: bundledDirectory());
    addTearDown(device.dispose);
    addTearDown(directory.dispose);
    await device.setManualLocation('Synthetic confirmed address');
    directory.selectCity(DirectoryCity.voronezh);
    await tester.pumpWidget(harness(device, directory, language: 'ru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Список на сдачу'));
    await tester.pumpAndSettle();
    final filter = find.widgetWithText(OptionChip, 'Общий анализ мочи');
    expect(filter, findsOneWidget);
    await tester.ensureVisible(filter);
    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(directory.testIds, {'test.urinalysis'});
    expect(
      directory.hits(doctors: false).map((h) => h.branch.network).toSet(),
      {'helix', 'invitro', 'sova'},
    );
    expect(find.text('Общий анализ мочи с микроскопией'), findsWidgets);
    expect(
      find.text('Анализ мочи общий (с микроскопией осадка)'),
      findsWidgets,
    );
    await tester.pumpWidget(harness(device, directory, language: 'en'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OptionChip, 'Urinalysis'), findsOneWidget);
    expect(directory.testIds, {'test.urinalysis'});
    expect(find.text('Общий анализ мочи с микроскопией'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'first test selection does not restore expansion state as a scroll offset',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
      final directory = DirectoryViewModel(catalog: bundledDirectory());
      addTearDown(device.dispose);
      addTearDown(directory.dispose);
      await device.setManualLocation('Synthetic confirmed address');
      directory.selectCity(DirectoryCity.voronezh);
      await tester.pumpWidget(harness(device, directory, language: 'ru'));
      await tester.pumpAndSettle();
      expect(directory.hits(doctors: false), hasLength(29));
      await tester.tap(find.text('Список на сдачу'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(
          OptionChip,
          'Клинический анализ крови с лейкоцитарной формулой без СОЭ',
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(directory.hits(doctors: false), hasLength(7));
      expect(find.byType(ErrorWidget), findsNothing);
      expect(
        find.byKey(const ValueKey('provider-sova-moskovsky:')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('provider-sova-nikitinskaya:')),
        findsOneWidget,
      );
      // Each transition remounts selectable addresses in a different result list.
      final filter = find.widgetWithText(
        OptionChip,
        'Клинический анализ крови с лейкоцитарной формулой без СОЭ',
      );
      for (var i = 0; i < 2; i++) {
        await tester.tap(filter);
        await tester.pumpAndSettle();
        expect(directory.hits(doctors: false), hasLength(29));
        expect(tester.takeException(), isNull);
        await tester.tap(filter);
        await tester.pumpAndSettle();
        expect(directory.hits(doctors: false), hasLength(7));
        expect(tester.takeException(), isNull);
        expect(find.byType(ErrorWidget), findsNothing);
      }
    },
  );

  for (final language in ['ru', 'en']) {
    testWidgets(
      'real catalogue filters and retains search through resize, $language',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final gateway = FakeDeviceAccess();
        final device = DeviceAccessViewModel(gateway: gateway);
        final directory = DirectoryViewModel(catalog: bundledDirectory());
        addTearDown(device.dispose);
        addTearDown(directory.dispose);
        await device.setManualLocation(
          'Санкт-Петербург, Литейный, 55А',
          suggestion: const DeviceLocation(
            address: 'Санкт-Петербург, Литейный, 55А',
            coordinates: DeviceCoordinates(59.935620751817, 30.346451736771),
          ),
        );
        await tester.pumpWidget(
          harness(
            device,
            directory,
            language: language,
            dark: language == 'ru',
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('provider-scandinavia-4:')),
          findsOneWidget,
        );
        expect(directory.hits(doctors: false).first.branch.id, 'scandinavia-4');
        expect(directory.hits(doctors: false).first.distanceMeters, 0);
        expect(gateway.locateCalls, 0);
        final search = find.byKey(const Key('directory-lab-search'));
        await tester.enterText(search, 'Ферритин');
        await tester.pumpAndSettle();
        expect(directory.hits(doctors: false), isNotEmpty);
        expect(find.byKey(const Key('provider-scandinavia-4:')), findsNothing);
        tester.view.physicalSize = const Size(1024, 768);
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(search).controller!.text, 'Ферритин');
        expect(directory.origin!.latitude, closeTo(59.935620751817, .000001));
        expect(gateway.locateCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'selected address suggestion recalculates city and nearest branch',
    (tester) async {
      const address = 'Воронеж, Никитинская улица, 52';
      final lookup = FakeAddressLookup()
        ..suggestions = [
          const DeviceLocation(
            address: address,
            coordinates: DeviceCoordinates(51.663161383652, 39.189740436175),
          ),
        ];
      final device = DeviceAccessViewModel(
        gateway: FakeDeviceAccess(),
        addressLookup: lookup,
      );
      final directory = DirectoryViewModel(catalog: bundledDirectory());
      addTearDown(device.dispose);
      addTearDown(directory.dispose);
      await device.setManualLocation(
        'Санкт-Петербург',
        suggestion: const DeviceLocation(
          address: 'Санкт-Петербург',
          coordinates: DeviceCoordinates(59.93, 30.33),
        ),
      );
      await tester.pumpWidget(harness(device, directory));
      await tester.pumpAndSettle();
      expect(find.byType(DemoBanner), findsNothing);
      await tester.tap(find.byKey(const Key('choose-directory-location')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('manual-location')),
        'Воронеж Никитинская 52',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.tap(find.text(address));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('apply-manual-location')),
      );
      await tester.tap(find.byKey(const Key('apply-manual-location')));
      await tester.pumpAndSettle();
      expect(directory.city, DirectoryCity.voronezh);
      expect(
        directory.hits(doctors: false).first.branch.id,
        'sova-nikitinskaya',
      );
      expect(directory.hits(doctors: false).first.distanceMeters, 0);
      expect(find.textContaining('0 m straight-line'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'doctor practice has real contacts and external booking command',
    (tester) async {
      final opened = <Uri>[];
      final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
      final directory = DirectoryViewModel(
        catalog: bundledDirectory(),
        openUrl: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      addTearDown(device.dispose);
      addTearDown(directory.dispose);
      await device.setManualLocation(
        'Воронеж',
        suggestion: const DeviceLocation(
          address: 'Воронеж',
          coordinates: DeviceCoordinates(51.663161383652, 39.189740436175),
        ),
      );
      await tester.pumpWidget(harness(device, directory, doctors: true));
      await tester.pumpAndSettle();
      expect(find.text('Самотин Александр Николаевич'), findsOneWidget);
      final book = find.text('Book on website').first;
      await tester.ensureVisible(book);
      await tester.tap(book);
      await tester.pump();
      expect(opened.single.host, 'voronezh.sovamed.ru');
      expect(directory.hits(doctors: true).first.distanceMeters, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('city-level address does not masquerade as a precise origin', (
    tester,
  ) async {
    final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
    final directory = DirectoryViewModel(catalog: bundledDirectory());
    addTearDown(device.dispose);
    addTearDown(directory.dispose);
    await device.setManualLocation(
      'Saint Petersburg',
      suggestion: const DeviceLocation(
        address: 'Saint Petersburg',
        coordinates: DeviceCoordinates(59.93, 30.33),
        isAddressPoint: false,
      ),
    );
    await tester.pumpWidget(harness(device, directory));
    await tester.pumpAndSettle();
    expect(directory.origin, isNull);
    expect(
      directory.hits(doctors: false).every((h) => h.distanceMeters == null),
      isTrue,
    );
    expect(find.textContaining('Select an address suggestion'), findsOneWidget);
  });

  testWidgets('long selected tests fit a narrow display at large text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
    final directory = DirectoryViewModel(catalog: bundledDirectory());
    addTearDown(device.dispose);
    addTearDown(directory.dispose);
    await device.setManualLocation(
      'Воронеж, Никитинская, 52',
      suggestion: const DeviceLocation(
        address: 'Воронеж, Никитинская, 52',
        coordinates: DeviceCoordinates(51.663161383652, 39.189740436175),
      ),
    );
    await tester.pumpWidget(
      harness(device, directory, language: 'ru', dark: true),
    );
    await tester.pumpAndSettle();
    directory.toggleTest('test.cbc-differential-no-esr');
    await tester.pumpAndSettle();
    expect(directory.hits(doctors: false), isNotEmpty);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Список на сдачу'));
    await tester.tap(find.text('Список на сдачу'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo lab details and booking match the sample at 480 dp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
    final directory = DirectoryViewModel(catalog: bundledDirectory());
    addTearDown(device.dispose);
    addTearDown(directory.dispose);
    directory.toggleTest('test.scandinavia.cbc-expanded');
    directory.toggleTest('test.ferritin');
    await tester.pumpWidget(
      harness(
        device,
        directory,
        language: 'ru',
        demoLabs: true,
        requestLocationOnOpen: false,
      ),
    );
    await tester.pumpAndSettle();
    final selection = find.text('Список на сдачу');
    final basic = find.text('+ Базовый набор');
    expect(
      tester.getCenter(basic).dy,
      closeTo(tester.getCenter(selection).dy, 5),
    );
    expect(
      tester.getCenter(basic).dx,
      greaterThan(tester.getCenter(selection).dx),
    );
    await tester.tap(selection);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(basic).dy,
      greaterThan(tester.getBottomLeft(selection).dy),
    );
    await tester.tap(selection);
    await tester.pumpAndSettle();
    final palette = OrangePalette.light;
    Finder markedCard(Color color) => find.byWidgetPredicate(
      (widget) => widget is PaperCard && widget.borderColor == color,
    );
    Finder details(Finder card, String text) =>
        find.descendant(of: card, matching: find.text(text));
    final card = markedCard(OrangePalette.orange);
    final cheapest = markedCard(palette.green);
    final closest = markedCard(palette.blue);
    for (final text in [
      'МедЛаб Центр',
      'Лиговский пр., 45 · 7:00–19:00 · результат 1–2 дня',
      'Оптимально',
      '1\u00a0140 ₽',
      'анализы 940 ₽ + взятие крови 200 ₽',
      '1,6 км',
      '~16 мин в пути',
    ]) {
      expect(details(card, text), findsOneWidget);
    }
    expect(details(cheapest, 'БиоТест'), findsOneWidget);
    expect(details(cheapest, 'Дешевле всего'), findsOneWidget);
    expect(details(cheapest, '~48 мин в пути'), findsOneWidget);
    expect(details(closest, 'Лаборатория «Невская»'), findsOneWidget);
    expect(details(closest, 'Ближе всего'), findsOneWidget);
    expect(details(closest, '~10 мин в пути'), findsOneWidget);
    expect(find.text('ДРУГИЕ ЛАБОРАТОРИИ РЯДОМ'), findsOneWidget);
    expect(
      tester.getTopLeft(card).dy,
      lessThan(tester.getTopLeft(cheapest).dy),
    );
    expect(
      tester.getTopLeft(cheapest).dy,
      lessThan(tester.getTopLeft(closest).dy),
    );
    expect(
      tester.getTopLeft(details(card, '1,6 км')).dx,
      greaterThan(tester.getTopLeft(details(card, '1\u00a0140 ₽')).dx),
    );
    final button = find.descendant(
      of: card,
      matching: find.widgetWithText(FilledButton, 'Записаться на сайте'),
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    final buttonBox = tester.getRect(button);
    final cardBox = tester.getRect(card);
    expect(buttonBox.width, greaterThan(cardBox.width - 40));
    expect(buttonBox.top, greaterThan(tester.getRect(card).center.dy));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('МедЛаб Центр'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo lab address edits and retries stay in the example', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 840);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final gateway = FakeDeviceAccess();
    final device = DeviceAccessViewModel(gateway: gateway);
    final storage = MemoryLocationRepository();
    final directory = DirectoryViewModel(
      catalog: bundledDirectory(),
      exampleLocationRepository: storage,
    );
    addTearDown(device.dispose);
    addTearDown(directory.dispose);
    await device.setManualLocation('Synthetic working address');
    directory.toggleTest('test.ferritin');
    await tester.pumpWidget(
      harness(
        device,
        directory,
        dark: true,
        demoLabs: true,
        requestLocationOnOpen: false,
      ),
    );
    await tester.pumpAndSettle();
    const defaultAddress = 'Saint Petersburg, Marata Street';
    expect(find.text(defaultAddress), findsOneWidget);
    final change = find.byKey(const Key('choose-directory-location'));
    final address = find.byKey(const Key('demo-lab-address'));
    final done = find.byKey(const Key('save-demo-lab-address'));
    await tester.tap(change);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(address).controller!.text, defaultAddress);
    final sample = find.text('Use the demo location');
    await tester.ensureVisible(sample);
    await tester.tap(sample);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(address).controller!.text,
      'Saint Petersburg, demo location',
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text(defaultAddress), findsOneWidget);

    await tester.tap(change);
    await tester.pumpAndSettle();
    const newAddress = 'Synthetic example street 2';
    await tester.enterText(address, newAddress);
    await tester.pumpAndSettle();
    await tester.ensureVisible(done);
    storage.fail = true;
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save the example address. Try again.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(address).controller!.text, newAddress);
    expect(directory.exampleAddress, isNull);
    storage.fail = false;
    await tester.ensureVisible(done);
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(find.text(newAddress), findsOneWidget);
    expect(device.location?.address, 'Synthetic working address');
    expect(directory.origin, isNull);
    expect(gateway.locateCalls, 0);
    final restored = DirectoryViewModel(
      catalog: bundledDirectory(),
      exampleLocationRepository: storage,
    );
    addTearDown(restored.dispose);
    await restored.restoreExampleAddress();
    expect(restored.exampleAddress, newAddress);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo doctor keeps the reference action and books via dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final device = DeviceAccessViewModel(gateway: FakeDeviceAccess());
    final directory = DirectoryViewModel(
      catalog: bundledDirectory(),
      sampleDoctorSpecialties: true,
    );
    addTearDown(device.dispose);
    addTearDown(directory.dispose);
    await tester.pumpWidget(
      harness(
        device,
        directory,
        language: 'ru',
        doctors: true,
        demoAppointments: true,
        requestLocationOnOpen: false,
      ),
    );
    await tester.pumpAndSettle();
    final search = find.byKey(const Key('directory-doctor-search'));
    expect(
      tester.widget<TextField>(search).decoration?.hintText,
      'Специальность или фамилия',
    );
    final specialties = find.text('Выбранные специальности');
    await tester.tap(specialties);
    await tester.pumpAndSettle();
    final option = find.widgetWithText(OptionChip, 'терапевт');
    expect(option, findsOneWidget);
    await tester.tap(specialties);
    await tester.pumpAndSettle();
    expect(option, findsNothing);
    final doctor = find.text('Кузнецов И. В.');
    for (final query in ['Кузнецов', 'терапевт', 'МедЛаб Центр']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();
      expect(doctor, findsOneWidget, reason: query);
    }
    final doctorCard = find
        .ancestor(of: doctor, matching: find.byType(PaperCard))
        .first;
    final title = tester.getTopLeft(doctor);
    expect(title.dx - tester.getTopLeft(doctorCard).dx, greaterThan(45));
    tester.view.physicalSize = const Size(320, 884);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(doctor, findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(480, 900);
    tester.platformDispatcher.textScaleFactorTestValue = 1;
    await tester.enterText(search, '');
    await tester.pumpAndSettle();
    final book = find.text('Записаться на сайте');
    expect(book, findsWidgets);
    final button = find.widgetWithText(FilledButton, 'Записаться на сайте');
    expect(button, findsWidgets);
    await tester.ensureVisible(button.first);
    await tester.pumpAndSettle();
    final card = find
        .ancestor(of: button.first, matching: find.byType(PaperCard))
        .first;
    final buttonBox = tester.getRect(button.first);
    final cardBox = tester.getRect(card);
    expect(buttonBox.width, greaterThan(cardBox.width - 40));
    expect(buttonBox.top, greaterThan(tester.getRect(card).center.dy));
    await tester.tap(button.first);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('Клиника'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'demo therapists follow the Moscow clock and place the reference above the clinic',
    (tester) async {
      tester.view.physicalSize = const Size(480, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      String? reference;
      Future<void> showAt(int moscowHour) => tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DemoAppointmentView(
                specialties: const ['терапевт'],
                query: '',
                today: DateTime.utc(2026, 12, 9, moscowHour - 3),
                onReference: (specialty) => reference = specialty,
              ),
            ),
          ),
        ),
      );
      final cheaper = find.text('Кузнецов И. В.');
      final closer = find.text('Смирнова О. А.');
      final action = find.text('Справка об исследованиях →').first;
      await showAt(17);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(cheaper).dy,
        lessThan(tester.getTopLeft(closer).dy),
      );
      expect(find.text('Оптимально'), findsNothing);
      expect(find.text('Ближе всего'), findsOneWidget);
      expect(find.text('Дешевле всего'), findsOneWidget);
      expect(find.text('Быстрее всего'), findsOneWidget);
      expect(find.text('Ближайшая запись: сегодня, 18:00'), findsOneWidget);
      expect(
        tester.getTopLeft(action).dy,
        lessThan(tester.getTopLeft(find.textContaining('МедЛаб Центр')).dy),
      );
      await tester.tap(action);
      expect(reference, 'терапевт');

      await showAt(19);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(closer).dy,
        lessThan(tester.getTopLeft(cheaper).dy),
      );
      expect(find.text('Ближайшая запись: уточнить на сайте'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'demo doctor rejects invalid slots and advances expired weekly slots',
    () {
      DemoAppointment appointment(String slot) =>
          DemoAppointment('Example', 'Example', '', '', 1, 100, slot, '');
      final wednesday = DateTime.utc(2026, 12, 9, 17);
      expect(appointment('сегодня, 17:00').minutesUntil(wednesday), 0);
      expect(appointment('ср, 16:00').minutesUntil(wednesday), 7 * 1440 - 60);
      for (final slot in [
        '',
        'сегодня, 25:00',
        'завтра, 08:99',
        'сегодня, 16:00',
      ]) {
        expect(appointment(slot).minutesUntil(wednesday), isNull, reason: slot);
      }
    },
  );
}
