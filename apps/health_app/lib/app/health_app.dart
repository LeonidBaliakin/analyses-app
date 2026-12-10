import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:design_system/design_system.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/settings.dart';
import '../features/sharing/sharing.dart';
import '../features/results/results.dart';
import '../features/capture/capture.dart';
import '../presentation/result_actions.dart';
import '../presentation/planned_results.dart';
import '../data/processing/demo_upload_context_repository.dart';

import 'package:document_domain/document_domain.dart';
import 'package:medical_domain/medical_domain.dart';

import '../features/charts/charts.dart';
import '../features/records/records.dart';
import '../features/documents/documents.dart';
import '../features/processing/processing.dart';
import '../features/reports/reports.dart';
import '../features/sync/sync.dart';
import '../features/account/account.dart';
import '../features/device_access/device_access.dart';
import '../features/directory/directory.dart';

import 'package:provider_directory/provider_directory.dart';

import '../presentation/demo_catalog.dart';
import '../l10n/generated/app_localizations.dart';
import 'navigation/app_router.dart';

/// Owns and disposes the injected settings ViewModel and its router.
class HealthApp extends StatefulWidget {
  const HealthApp({
    required this.settings,
    required this.catalog,
    this.initialLocation,
    this.deviceAccess,
    this.records,
    this.originals,
    this.processing,
    this.reports,
    this.sync,
    this.account,
    this.directory,
    this.exampleLocationRepository,
    this.supportDraftStore,
    super.key,
  });

  final SettingsViewModel settings;
  final DemoCatalog catalog;
  final String? initialLocation;
  final DeviceAccessViewModel? deviceAccess;
  final RecordsViewModel? records;
  final OriginalsViewModel? originals;
  final ProcessingViewModel? processing;
  final ReportsViewModel? reports;
  final SyncViewModel? sync;
  final AccountViewModel? account;
  final DirectoryViewModel? directory;
  final LocationRepository? exampleLocationRepository;
  final SupportDraftStore? supportDraftStore;

  @override
  State<HealthApp> createState() => _HealthAppState();
}

class _HealthAppState extends State<HealthApp> {
  final _showDemo = ValueNotifier(false);
  final _anchors = SpotlightAnchors();
  final _navigationKey = GlobalKey<NavigatorState>();
  final _sharing = SharingViewModel();
  final _demoUploads = DemoUploadContextRepository();
  int _demoSequence = 0;
  String _newId() =>
      widget.records?.newId() ??
      'preview-${DateTime.now().microsecondsSinceEpoch}-${_demoSequence++}';

  PrepareUploadContext _beginUploadSelection() {
    final local = widget.records != null && !_showDemo.value;
    return (attachment, source) => _uploadContext(attachment, source, local);
  }

  Future<UploadContextViewModel?> _uploadContext(
    SelectedAttachment attachment,
    AttachmentSource source,
    bool local,
  ) async {
    if (!mounted) return null;
    final size = await attachment.length();
    if (size < 1 || size > maxOriginalBytes) {
      throw const OriginalFailure('size');
    }
    final bytes = await attachment.readBytes();
    if (bytes.isEmpty ||
        bytes.length > maxOriginalBytes ||
        bytes.length != size) {
      throw const OriginalFailure('size');
    }
    final selection = originalSha256(bytes);
    final records = widget.records;
    final originals = widget.originals;
    if (local && originals != null) {
      final context = _navigationKey.currentContext;
      if (context == null || !context.mounted) return null;
      final saved = await originals.importAnalysis(
        attachment.name,
        bytes,
        source,
        defaultOwnerName: AppLocalizations.of(context).labVisitDefaultProfile,
      );
      if (!saved) throw OriginalFailure(originals.error ?? 'failed');
      if (records!.profile == null) await records.load();
    }
    if (!mounted) return null;
    final repository = local ? records!.uploadContexts : _demoUploads;
    final profile = local ? RecordsViewModel.profileId : 'synthetic-preview';
    final courses = local
        ? records!
              .ofKind(RecordKind.medication)
              .map((e) => e.record as MedicationCourse)
              .where((c) => c.activeOn(records.today))
              .toList()
        : <MedicationCourse>[];
    final vm = UploadContextViewModel(
      draft: UploadContextDraft(
        id: 'attachment-$selection',
        profileId: profile,
        selectionId: selection,
        originalMedicationIds: courses.map((c) => c.id),
        selectedMedicationIds: courses.map((c) => c.id),
      ),
      newId: _newId,
      repository: repository,
      courses: courses,
      isDemo: !local,
      confirm: local ? records!.confirmUploadContext : null,
    );
    if (local) {
      var revision = vm.draft.revision;
      vm.addListener(() {
        if (revision != vm.draft.revision) {
          revision = vm.draft.revision;
          records!.notifyUploadContextsChanged();
        }
      });
      await vm.load();
      if (!vm.draft.confirmed) await vm.saveDraft();
    }
    return vm;
  }

  Future<void> _openSelectedOriginal(
    BuildContext context,
    String selection, {
    bool review = false,
  }) async {
    final originals = widget.originals;
    if (originals == null) return;
    final original = originals.originals
        .where((item) => item.sha256 == selection)
        .firstOrNull;
    if (!context.mounted) return;
    if (original == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).originalsFailed)),
      );
      return;
    }
    final processing = widget.processing;
    if (review && processing != null) {
      await showProcessing(context, processing, original);
    } else {
      await showOriginalPreview(
        context,
        originals.repository,
        original,
        onExport: () => originals.export(original),
      );
    }
  }

  void _closeOverlays() {
    _navigationKey.currentState?.popUntil((route) => route.settings is Page);
  }

  Set<String> _selection(String key) =>
      widget.settings.preferences.uiSelections[key]?.toSet() ?? {};
  Future<void> _toggleResult(String key, String id) async {
    final saved = await widget.settings.toggleUiSelection(key, id);
    if (!saved && mounted) _selectionFailed(() => _toggleResult(key, id));
  }

  void _selectionFailed(VoidCallback retry) {
    final context = _navigationKey.currentContext;
    if (context == null || !context.mounted) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.summarySelectionSaveError),
        action: SnackBarAction(label: l.retry, onPressed: retry),
      ),
    );
  }

  Future<void> _takeAgain(List<String> ids) async {
    final saved = await widget.settings.addUiSelection('result.tests', ids);
    if (!mounted) return;
    if (saved) {
      _findLabs();
    } else {
      _selectionFailed(() => _takeAgain(ids));
    }
  }

  List<PlannedResult> _plannedResults(BuildContext context, bool doctors) {
    final key = doctors ? 'result.doctors' : 'result.tests',
        ids = _selection(doctors ? 'result.doctors' : 'result.tests');
    return [
      for (final r in widget.catalog.results)
        if (ids.contains(r.id))
          PlannedResult(
            id: r.id,
            label: r.name,
            onRemove: () => _toggleResult(key, r.id),
            onFind: doctors ? null : () => _searchLab(r.name),
          ),
    ];
  }

  void _searchLab(String name) {
    _activeDirectory.setQuery(name, doctors: false);
    _closeOverlays();
    _router.go('/labs');
  }

  void _findLabs() {
    final ids = _selection('result.tests');
    final names = [
      for (final r in widget.catalog.results)
        if (ids.contains(r.id)) r.name,
    ];
    // Discovery through existing source search, never an inferred result mapping.
    if (names.isNotEmpty) {
      _activeDirectory.setQuery(names.first, doctors: false);
    }
    _closeOverlays();
    _router.go('/labs');
  }

  void _findDoctors(List<String> names) {
    final ids = <String>{};
    for (final name in names) {
      for (final option in _activeDirectory.availableSpecialties('ru')) {
        final concept = _activeDirectory.catalog.specialties.concept(option.id);
        if (option.label.ru.toLowerCase() == name.toLowerCase() ||
            concept?.searchNames.any(
                  (s) => s.toLowerCase() == name.toLowerCase(),
                ) ==
                true) {
          ids.add(option.id);
        }
      }
    }
    _activeDirectory.addRequestedSpecialties(ids, names.firstOrNull ?? '');
    _closeOverlays();
    _router.go('/doctors');
  }

  late final _chartOptions = ChartOptions(
    initial: widget.settings.preferences.chartVisibility,
    save: widget.settings.saveChartVisibility,
  );
  late final _deviceAccess =
      widget.deviceAccess ??
      DeviceAccessViewModel(gateway: const UnavailableDeviceAccess());
  late AppPreferences _preferences = widget.settings.preferences;
  late final _directory =
      widget.directory ?? DirectoryViewModel(catalog: bundledDirectory());
  late final _sampleDirectory = _createSampleDirectory();
  DirectoryViewModel get _activeDirectory =>
      _showDemo.value ? _sampleDirectory : _directory;

  DirectoryViewModel _createSampleDirectory() {
    final model = DirectoryViewModel(
      catalog: bundledDirectory(),
      exampleLocationRepository: widget.exampleLocationRepository,
      sampleDoctorSpecialties: true,
    );
    unawaited(model.restoreExampleAddress());
    final options = model.availableTests('ru');
    for (final name in ['Общий анализ крови', 'Ферритин']) {
      final test = options
          .where((item) => item.label.ru.startsWith(name))
          .firstOrNull;
      if (test != null) model.toggleTest(test.id);
    }
    return model;
  }

  late final GoRouter _router = createAppRouter(
    widget.settings,
    widget.catalog,
    navigatorKey: _navigationKey,
    sharing: _sharing,
    demoUploads: _demoUploads,
    records: widget.records,
    originals: widget.originals,
    processing: widget.processing,
    reports: widget.reports,
    sync: widget.sync,
    account: widget.account,
    directory: _directory,
    sampleDirectory: _sampleDirectory,
    supportDraftStore: widget.supportDraftStore,
    showDemo: _showDemo,
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_applyAppearance);
    _directory.bindSelectionPersistence(
      widget.settings.setUiSelection,
      initialSelections: widget.settings.preferences.uiSelections,
    );
  }

  void _applyAppearance() {
    final next = widget.settings.preferences;
    if (next.language == _preferences.language &&
        next.themeMode == _preferences.themeMode) {
      return;
    }
    setState(() => _preferences = next);
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    restorationScopeId: 'health-app',
    routerConfig: _router,
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    locale: _preferences.language == AppLanguage.system
        ? null
        : Locale(_preferences.language.name),
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    // Interpolating the global theme rebuilds every mounted route per frame.
    // Local control feedback remains animated.
    themeAnimationDuration: Duration.zero,
    themeMode: switch (_preferences.themeMode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    },
    builder: (context, child) => DeviceAccessScope(
      model: _deviceAccess,
      child: SpotlightScope(
        anchors: _anchors,
        child: ChartOptionsScope(
          model: _chartOptions,
          child: ResultActionsScope(
            notifier: widget.settings,
            inTests: (id) => _selection('result.tests').contains(id),
            inDoctors: (id) => _selection('result.doctors').contains(id),
            toggleTest: (id) => _toggleResult('result.tests', id),
            toggleDoctor: (id) => _toggleResult('result.doctors', id),
            findLabs: _findLabs,
            takeAgain: _takeAgain,
            findDoctors: _findDoctors,
            openVisit: (context, visit) =>
                showResultSyntheticBlank(context, widget.catalog, visit),
            child: PlannedResultsScope(
              notifier: widget.settings,
              items: _plannedResults,
              child: UploadContextScope(
                beginSelection: _beginUploadSelection,
                openOriginal: widget.originals == null
                    ? null
                    : _openSelectedOriginal,
                reviewOriginal: widget.processing == null
                    ? null
                    : (context, selection) => _openSelectedOriginal(
                        context,
                        selection,
                        review: true,
                      ),
                child: UnobstructedPane(child: child!),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  void dispose() {
    widget.settings.removeListener(_applyAppearance);
    _router.dispose();
    _chartOptions.dispose();
    _sharing.dispose();
    _showDemo.dispose();
    _directory.dispose();
    _sampleDirectory.dispose();
    widget.account?.dispose();
    widget.sync?.dispose();
    widget.reports?.dispose();
    widget.records?.dispose();
    widget.originals?.dispose();
    widget.processing?.dispose();
    widget.settings.dispose();
    _deviceAccess.dispose();
    super.dispose();
  }
}
