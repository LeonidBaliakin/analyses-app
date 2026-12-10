import 'package:health_app/features/capture/src/event_capture_view.dart';

import 'dart:ui' show DisplayFeature, DisplayFeatureType, DisplayFeatureState;
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:local_store/local_store.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:health_app/app/health_app.dart';
import 'package:health_app/features/capture/capture.dart'
    show UploadContextForm;
import 'package:health_app/features/device_access/device_access.dart';
import 'package:health_app/features/documents/documents.dart';
import 'package:health_app/features/records/records.dart';
import 'package:health_app/features/settings/settings.dart';
import 'package:health_app/presentation/demo_catalog.dart';
import 'package:medical_domain/medical_domain.dart';
import 'package:medical_terminology/medical_terminology.dart';

import 'support/memory_preferences_repository.dart';
import 'support/memory_records_repository.dart';
import 'support/fake_device_access.dart';

Future<RecordsViewModel> launch(
  WidgetTester tester,
  HealthRecordsRepository repository, {
  String route = '/results',
  AppLanguage language = AppLanguage.en,
  AppThemeMode theme = AppThemeMode.light,
  GlobalKey? captureKey,
  TerminologyCatalog? terminology,
  DeviceAccessViewModel? deviceAccess,
  OriginalsViewModel? originals,
}) async {
  var sequence = 0;
  final model = RecordsViewModel(
    repository: repository,
    newId: () => 'id-${sequence++}',
    clock: () => DateTime(2026, 11, 24),
    terminology: terminology,
  );
  await model.load();
  final settingsRepository = MemoryPreferencesRepository()
    ..value = AppPreferences(
      language: language,
      themeMode: theme,
      introductionCompleted: true,
    );
  final settings = SettingsViewModel(repository: settingsRepository);
  await settings.load();
  final catalog = await tester.runAsync(DemoCatalog.load);
  final app = HealthApp(
    settings: settings,
    catalog: catalog!,
    records: model,
    initialLocation: route,
    deviceAccess: deviceAccess,
    originals: originals,
  );
  await tester.pumpWidget(
    captureKey == null ? app : RepaintBoundary(key: captureKey, child: app),
  );
  await tester.pumpAndSettle();
  return model;
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String field, String value) async {
  final finder = find.byKey(Key('record-$field'));
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pump();
}

Future<void> selectTerm(WidgetTester tester, String field, String label) async {
  await tap(tester, find.byKey(Key('term-$field')));
  await tap(tester, find.widgetWithText(MenuItemButton, label).last);
}

Future<void> addDetailedResult(WidgetTester tester, {bool ru = false}) async {
  final item = find.text(ru ? 'Добавить вручную' : 'Add manually');
  if (item.evaluate().isEmpty) {
    await tap(tester, find.text(ru ? 'Управление записями' : 'Manage records'));
  }
  await tap(tester, item);
}

Future<void> openResult(WidgetTester tester, String label) async {
  await tap(tester, find.byKey(const ValueKey('open-lab-visit')).first);
  await tap(tester, find.text(label));
}

MemoryRecordsRepository withProfile() => MemoryRecordsRepository()
  ..entries[RecordsViewModel.profileId] = const RecordEntry(
    MedicalProfile(id: RecordsViewModel.profileId, name: 'Synthetic person'),
    1,
  );

void main() {
  testWidgets(
    'one file selection imports valid reports despite a failed file',
    (tester) async {
      final directory = Directory.systemTemp.createTempSync('analyses-batch-');
      final file = File('${directory.path}/records.sqlite');
      var db = RecordsDatabase(NativeDatabase(file));
      addTearDown(() async {
        await db.close();
        directory.deleteSync(recursive: true);
      });

      final fixtures = {
        for (final name in ['first.pdf', 'unreadable.pdf', 'last.pdf'])
          name: Uint8List.fromList(utf8.encode('%PDF-1.7\n$name\n%%EOF')),
        'unsupported.txt': Uint8List.fromList(utf8.encode('Synthetic text')),
      };
      var readable = false;
      final attachments = [
        for (final entry in fixtures.entries)
          SelectedAttachment.withDeferredSize(
            name: entry.key,
            readSize: () async {
              if (entry.key == 'unreadable.pdf' && !readable) {
                throw const FileSystemException('Synthetic read failure');
              }
              return entry.value.length;
            },
            readBytes: () async => entry.value,
          ),
      ];
      final gateway = FakeDeviceAccess()..fileSelections = attachments;
      var sequence = 0;
      final originals = OriginalsViewModel(
        repository: db,
        profileId: RecordsViewModel.profileId,
        newId: () => 'original-${sequence++}',
        clock: () => DateTime.utc(2026, 12, 9),
        device: gateway,
        saveCopy: (_, _) async {},
        gatewayFactory: (_, _) =>
            throw UnsupportedError('No network in fixture'),
        acceptLocalAnalysis: (original, bytes, name) async {
          await db.importAnalysisOriginal(
            original,
            bytes,
            MedicalProfile(id: original.profileId, name: name),
          );
        },
      );
      final records = await launch(
        tester,
        db,
        deviceAccess: DeviceAccessViewModel(gateway: gateway),
        originals: originals,
      );
      await tap(tester, find.byKey(const Key('history-add-analysis')));
      final choose = find.text('File or PDF');
      await tap(tester, choose);
      expect(gateway.pickCalls, 1);
      expect(find.byType(UploadContextForm), findsOneWidget);
      expect(
        originals.originals.map((o) => o.fileName),
        unorderedEquals(['first.pdf', 'last.pdf']),
      );

      await tap(tester, find.byTooltip('Close').hitTestable().last);
      final failure = find.textContaining('unreadable.pdf\nCould not open');
      expect(failure, findsOneWidget);
      expect(
        find.textContaining('unsupported.txt\nSupported originals: PDF'),
        findsOneWidget,
      );
      expect(find.textContaining('Saving to medical history'), findsNothing);
      readable = true;
      await tap(tester, failure);
      await tap(tester, find.byTooltip('Close').hitTestable().last);
      expect(originals.originals, hasLength(3));
      expect(failure, findsNothing);

      gateway.fileSelections = [];
      await tap(tester, choose);
      expect(
        find.text('Selection cancelled. No file was added.'),
        findsOneWidget,
      );
      expect(originals.originals, hasLength(3));

      gateway.fileSelections = [attachments.first, attachments[2]];
      await tap(tester, choose);
      expect(originals.originals, hasLength(3));
      expect(
        records.entries.where((entry) => entry.record is LabResult),
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
      db = RecordsDatabase(NativeDatabase(file));
      final persisted = (await tester.runAsync(
        () => db.listOriginals(RecordsViewModel.profileId),
      ))!;
      expect(
        persisted.map((o) => o.fileName),
        unorderedEquals(['first.pdf', 'unreadable.pdf', 'last.pdf']),
      );
      for (final original in persisted) {
        final restored = await tester.runAsync(
          () => db.readOriginal(original.profileId, original.originalId),
        );
        expect(restored, fixtures[original.fileName]);
      }
    },
  );

  testWidgets(
    'manual visit shows the local date without changing its stored value',
    (tester) async {
      final repository = MemoryRecordsRepository();
      await launch(tester, repository, language: AppLanguage.ru);
      await tap(tester, find.byKey(const Key('history-add-analysis')));
      await tap(tester, find.text('Внести вручную'));
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('record-date')))
            .controller!
            .text,
        '24.11.2026',
      );
      await enter(tester, 'date', '05.12.2026');
      await enter(tester, 'laboratory', 'Test Lab');
      await enter(tester, 'name', 'Synthetic assay');
      await enter(tester, 'value', '5,20');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tap(tester, find.widgetWithText(FilledButton, 'Сохранить'));
      await tap(tester, find.text('Подтвердить и сохранить'));
      final stored = repository.entries.values
          .map((entry) => entry.record)
          .whereType<LabResult>()
          .single;
      expect(stored.date, CalendarDate(2026, 12, 5));
      expect(stored.value.raw, '5,20');
    },
  );

  testWidgets(
    'first visit opens directly, saves atomically on retry and deletes the group',
    (tester) async {
      final repository = MemoryRecordsRepository();
      await launch(tester, repository);
      expect(find.text('Test visits'), findsOneWidget);
      expect(find.byKey(const Key('create-profile')), findsNothing);
      await tap(tester, find.byKey(const Key('history-add-analysis')));
      await tap(tester, find.text('Add manually'));
      expect(find.text('Enter results manually'), findsOneWidget);
      expect(repository.mutations, isEmpty);
      await enter(tester, 'laboratory', 'Synthetic lab');
      await enter(tester, 'name', 'Synthetic assay A');
      await enter(tester, 'value', '5,200');
      await enter(tester, 'lower', '1');
      await enter(tester, 'upper', '8');
      await tap(tester, find.text('Add indicator'));
      Finder second(String field) => find.byWidgetPredicate(
        (widget) =>
            widget is TextFormField &&
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('visit-') &&
            (widget.key! as ValueKey<String>).value.endsWith('-$field'),
      );
      await tester.ensureVisible(second('name'));
      await tester.enterText(second('name'), 'Synthetic assay B');
      await tester.ensureVisible(second('value'));
      await tester.enterText(second('value'), '4.100');
      final save = find.widgetWithText(FilledButton, 'Save');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tap(tester, save);
      expect(repository.mutations, isEmpty);
      repository.failWrite = true;
      await tap(tester, find.text('Confirm and save'));
      expect(repository.entries, isEmpty);
      expect(find.text('Enter results manually'), findsOneWidget);
      repository.failWrite = false;
      await tap(tester, save);
      await tap(tester, find.text('Confirm and save'));
      final profile = repository.entries[RecordsViewModel.profileId]!.record;
      expect(profile, isA<MedicalProfile>());
      expect((profile as MedicalProfile).name, 'My profile');
      expect(profile.birthDate, isNull);
      expect(find.text('Synthetic lab'), findsOneWidget);
      final results = repository.entries.values
          .map((entry) => entry.record)
          .whereType<LabResult>()
          .toList();
      expect(results, hasLength(2));
      expect(results.map((r) => r.visitId).toSet(), hasLength(1));
      expect(results.first.visitId, isNotNull);
      expect(
        results.map((r) => r.value.raw),
        unorderedEquals(['5,200', '4.100']),
      );
      await tap(tester, find.byKey(const ValueKey('open-lab-visit')));
      expect(find.textContaining('Original reference: 1 – 8'), findsOneWidget);
      await tap(tester, find.byTooltip('Close'));
      await tap(tester, find.byTooltip('Delete'));
      expect(find.text('Delete this lab visit?'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(
        repository.entries.values
            .where((e) => e.record is LabResult)
            .every((e) => e.deleted),
        isTrue,
      );
    },
  );

  testWidgets(
    'editing a value preserves the saved release and historical label',
    (tester) async {
      final active = bundledTerminology.active;
      final old = TerminologyRelease(
        id: 'synthetic-historical-release',
        source: 'Synthetic fixture',
        usage: 'Test only',
        indicators: [
          for (final c in active.indicators)
            IndicatorConcept(
              id: c.id,
              label: c.id == 'indicator.hemoglobin.blood'
                  ? const TerminologyLabel(
                      ru: 'Историческое название',
                      en: 'Historical hemoglobin',
                    )
                  : c.label,
              specimen: c.specimen,
              specimenNames: c.specimenNames,
              unitIds: c.unitIds,
            ),
        ],
        units: active.units,
        indicatorAliases: active.indicatorAliases,
        unitAliases: active.unitAliases,
      );
      final repository = withProfile()
        ..entries['historical-result'] = RecordEntry(
          LabResult(
            id: 'historical-result',
            profileId: RecordsViewModel.profileId,
            name: 'HGB',
            unit: 'г/л',
            value: const SourceValue('1,00', ResultValueKind.numeric),
            date: CalendarDate(2026, 11, 24),
            category: AnalysisCategory.blood,
            coding: old.confirm(
              indicatorId: 'indicator.hemoglobin.blood',
              unitId: 'unit.g-per-l',
              sourceName: 'HGB',
              sourceUnit: 'г/л',
              sourceLaboratory: '',
              sourceSpecimen: '',
              sourceMethod: '',
            ),
          ),
          1,
        );
      await launch(
        tester,
        repository,
        terminology: TerminologyCatalog(
          releases: [old, active],
          activeReleaseId: active.id,
        ),
      );
      await openResult(tester, 'HGB');
      expect(
        find.text('Dictionary indicator: Historical hemoglobin'),
        findsOneWidget,
      );
      await tap(tester, find.text('Edit'));
      expect(find.text('Historical hemoglobin'), findsOneWidget);
      await enter(tester, 'value', '9,00');
      await tap(tester, find.byKey(const Key('record-save')));
      expect(
        (repository.mutations.single.record as LabResult)
            .coding!
            .terminologyReleaseId,
        old.id,
      );
      expect(
        (repository.mutations.single.record as LabResult).value.raw,
        '9,00',
      );
    },
  );

  for (final language in [AppLanguage.en, AppLanguage.ru]) {
    testWidgets(
      'explicit dictionary selection, retry and resizing in ${language.name}',
      (tester) async {
        final ru = language == AppLanguage.ru;
        tester.view.physicalSize = const Size(375, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = withProfile()..failWrite = true;
        await launch(
          tester,
          repository,
          language: language,
          theme: ru ? AppThemeMode.dark : AppThemeMode.light,
        );
        await addDetailedResult(tester, ru: ru);
        await enter(tester, 'name', 'HGB');
        await enter(tester, 'value', '0,0100');
        await enter(tester, 'unit', 'г/л');
        final indicator = ru ? 'Гемоглобин в крови' : 'Hemoglobin in blood';
        await selectTerm(tester, 'indicator', indicator);
        await selectTerm(
          tester,
          'unit',
          ru ? 'g/L · Грамм на литр' : 'g/L · Gram per litre',
        );
        tester.view.physicalSize = const Size(1000, 800);
        tester.view.displayFeatures = const [
          DisplayFeature(
            bounds: Rect.fromLTWH(490, 0, 20, 800),
            type: DisplayFeatureType.hinge,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ];
        await tester.pumpAndSettle();
        tester.view.displayFeatures = const [];
        tester.view.physicalSize = const Size(844, 390);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpAndSettle();
        expect(find.text(indicator), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tap(tester, find.byKey(const Key('record-save')));
        expect(repository.mutations, isEmpty);
        expect(find.text(indicator), findsOneWidget);
        repository.failWrite = false;
        await tap(tester, find.byKey(const Key('record-save')));
        final saved = repository.mutations.single.record as LabResult;
        expect(saved.name, 'HGB');
        expect(saved.unit, 'г/л');
        expect(saved.value.raw, '0,0100');
        expect(saved.coding!.indicatorId, 'indicator.hemoglobin.blood');
        expect(saved.coding!.unitId, 'unit.g-per-l');
        expect(
          saved.coding!.terminologyReleaseId,
          bundledTerminology.activeReleaseId,
        );
        await openResult(tester, 'HGB');
        expect(
          find.text(
            '${ru ? 'Показатель из словаря' : 'Dictionary indicator'}: $indicator',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'source changes clear an explicit selection without rewriting the input',
    (tester) async {
      final repository = withProfile();
      await launch(tester, repository);
      await addDetailedResult(tester);
      await enter(tester, 'name', 'Glucose');
      await enter(tester, 'value', '5,20');
      expect(find.textContaining('Several concepts match.'), findsOneWidget);
      await selectTerm(tester, 'indicator', 'Glucose in plasma');
      await enter(tester, 'laboratory', 'Changed synthetic lab');
      expect(find.textContaining('Source details changed.'), findsOneWidget);
      expect(find.text('Leave unlinked'), findsOneWidget);
      await tap(tester, find.byKey(const Key('record-save')));
      expect((repository.mutations.single.record as LabResult).coding, isNull);
      expect((repository.mutations.single.record as LabResult).name, 'Glucose');
    },
  );

  testWidgets('real SQLite flow: correction history, restart and deletion', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'analyses-ui-sqlite-',
    );
    final file = File('${directory.path}/records.sqlite');
    var db = RecordsDatabase(NativeDatabase(file));
    addTearDown(() async {
      await db.close();
      directory.deleteSync(recursive: true);
    });
    await tester.runAsync(
      () => db.commit(
        const RecordMutation(
          operationId: 'seed-profile',
          record: MedicalProfile(
            id: RecordsViewModel.profileId,
            name: 'Synthetic person',
          ),
          expectedRevision: 0,
        ),
      ),
    );
    await launch(tester, db);
    await addDetailedResult(tester);
    await enter(tester, 'name', 'Synthetic durable assay');
    await enter(tester, 'value', '1,00');
    await enter(tester, 'unit', 'г/л');
    await selectTerm(tester, 'indicator', 'Hemoglobin in blood');
    await selectTerm(tester, 'unit', 'g/L · Gram per litre');
    await tap(tester, find.byKey(const Key('record-save')));
    await openResult(tester, 'Synthetic durable assay');
    await tap(tester, find.text('Edit'));
    await enter(tester, 'value', '2,00');
    await tap(tester, find.byKey(const Key('record-save')));
    final before = await tester.runAsync(
      () => db.read(RecordsViewModel.profileId),
    );
    final result = before!.singleWhere((e) => e.record is LabResult);
    expect(result.revision, 2);
    expect((result.record as LabResult).coding!.unitId, 'unit.g-per-l');
    final history = await tester.runAsync(
      () => db.history(RecordsViewModel.profileId, result.record.id),
    );
    expect((history!.last.record as LabResult).value.raw, '1,00');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
    db = RecordsDatabase(NativeDatabase(file));
    await launch(tester, db);
    expect(find.byKey(const ValueKey('open-lab-visit')), findsOneWidget);
    await openResult(tester, 'Synthetic durable assay');
    await tap(tester, find.text('Edit'));
    expect(find.text('Hemoglobin in blood'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('record-value')))
          .controller!
          .text,
      '2,00',
    );
    await tap(tester, find.text('Delete'));
    await tap(tester, find.widgetWithText(TextButton, 'Delete').last);
    expect(find.text('Synthetic durable assay'), findsNothing);
    final deleted = await tester.runAsync(
      () => db.history(RecordsViewModel.profileId, result.record.id),
    );
    expect(deleted, hasLength(3));
    expect(deleted!.first.deleted, isTrue);
  });
  testWidgets(
    'create profile, manually add a result, search and open details',
    (tester) async {
      final repository = MemoryRecordsRepository();
      await launch(tester, repository);
      expect(find.text('Ferritin'), findsNothing);
      await tap(tester, find.text('Manage records'));
      await tap(tester, find.byKey(const Key('create-profile')));
      await enter(tester, 'name', 'Synthetic person');
      await enter(tester, 'birthDate', '1990-02-31');
      await tap(tester, find.byKey(const Key('record-save')));
      expect(find.text('Enter a valid date as YYYY-MM-DD'), findsOneWidget);
      await enter(tester, 'birthDate', '1990-02-28');
      await tap(tester, find.byKey(const Key('record-save')));
      expect(
        repository.entries[RecordsViewModel.profileId]?.record,
        isA<MedicalProfile>(),
      );
      await addDetailedResult(tester);
      await enter(tester, 'name', 'Synthetic assay');
      await enter(tester, 'value', '0,0100');
      await enter(tester, 'unit', 'test-unit');
      await enter(tester, 'reference', '0,001–0,020');
      await enter(tester, 'laboratory', 'Synthetic lab');
      await tap(tester, find.byKey(const Key('record-save')));
      expect(
        repository.entries.values
            .map((e) => e.record)
            .whereType<LabResult>()
            .single
            .value
            .raw,
        '0,0100',
      );
      await tester.enterText(
        find.byKey(const Key('local-result-search')),
        'Synthetic lab',
      );
      await tester.pumpAndSettle();
      await openResult(tester, 'Synthetic assay');
      expect(find.text('Original reference: 0,001–0,020'), findsOneWidget);
      expect(find.text('Laboratory: Synthetic lab'), findsOneWidget);
      expect(find.text('Manually entered and confirmed'), findsOneWidget);
    },
  );
  testWidgets('failed save retains input and retry uses the same command id', (
    tester,
  ) async {
    final repository = withProfile()..failWrite = true;
    await launch(tester, repository);
    await addDetailedResult(tester);
    await enter(tester, 'name', 'Synthetic assay');
    await enter(tester, 'value', '5,200');
    await tap(tester, find.byKey(const Key('record-save')));
    expect(find.textContaining('Could not save.'), findsWidgets);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('record-value')))
          .controller!
          .text,
      '5,200',
    );
    repository.failWrite = false;
    await tap(tester, find.byKey(const Key('record-save')));
    expect(repository.mutations, hasLength(1));
    expect(find.byKey(const ValueKey('open-lab-visit')), findsOneWidget);
  });
  testWidgets(
    'RU dark form retains input across rotation, hinge and large text',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = withProfile();
      await launch(
        tester,
        repository,
        language: AppLanguage.ru,
        theme: AppThemeMode.dark,
      );
      await addDetailedResult(tester, ru: true);
      await enter(tester, 'name', 'Синтетический показатель');
      await enter(tester, 'value', '1,00');
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.displayFeatures = const [
        DisplayFeature(
          bounds: Rect.fromLTWH(490, 0, 20, 800),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ];
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('record-name')))
            .controller!
            .text,
        'Синтетический показатель',
      );
      tester.view.displayFeatures = const [];
      tester.view.physicalSize = const Size(844, 390);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tap(tester, find.byKey(const Key('record-save')));
      expect(repository.mutations, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'course rejects inverted dates; measurement retains source and explicit time',
    (tester) async {
      final repository = withProfile();
      await launch(tester, repository, route: '/profile');
      await tap(tester, find.text('Medications and supplements'));
      final capture = tester
          .widget<EventCaptureView>(find.byType(EventCaptureView))
          .model;
      final rowId = capture.rows!.single.id;
      Future<void> fill(String key, String value) async {
        final field = find.byKey(ValueKey('$rowId:$key'));
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }

      await fill('name', 'Synthetic course');
      await fill('from', '2026-01-20');
      await fill('to', '2026-01-19');
      await tap(tester, find.widgetWithText(FilledButton, 'Add'));
      expect(find.text('Check the entered fields.'), findsOneWidget);
      await fill('to', '2026-12-01');
      await tap(tester, find.widgetWithText(FilledButton, 'Add'));
      expect(find.textContaining('Synthetic course'), findsOneWidget);
      await tap(tester, find.byTooltip('Close'));
      await tap(tester, find.text('Weight'));
      await tap(tester, find.text('Add measurement'));
      await enter(tester, 'name', 'Synthetic glucose');
      await enter(tester, 'value', '5,10');
      await enter(tester, 'time', '08:15');
      await enter(tester, 'offset', '+03:00');
      await enter(tester, 'source', 'Synthetic meter');
      await tap(tester, find.byKey(const Key('record-save')));
      final measurement = repository.entries.values
          .map((e) => e.record)
          .whereType<HomeMeasurement>()
          .single;
      expect(measurement.minuteOfDay, 495);
      expect(measurement.utcOffsetMinutes, 180);
      expect(measurement.source, 'Synthetic meter');
      expect(measurement.value.raw, '5,10');
    },
  );
}
