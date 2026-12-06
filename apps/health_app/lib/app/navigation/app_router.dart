import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medical_domain/medical_domain.dart';

import '../../features/capture/capture.dart';
import '../../features/device_access/device_access.dart';
import '../../features/directory/directory.dart';
import '../../features/documents/documents.dart';
import '../../features/processing/processing.dart';
import '../../features/reports/reports.dart';
import '../../features/results/results.dart';
import '../../data/reports/export_report.dart';
import '../../data/catalog/visit_checklist_repository.dart';
import '../../presentation/context_chart_data.dart';
import '../../data/reports/history_pdf.dart';
import '../../features/sync/sync.dart';
import '../../features/account/account.dart';
import '../../features/introduction/introduction.dart';
import '../../features/history/history.dart';
import '../../features/profile/profile.dart';
import '../../features/records/records.dart';
import '../../features/settings/settings.dart';
import '../../features/sharing/sharing.dart';
import '../../features/summary/summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../presentation/demo_catalog.dart';
import '../../presentation/reference_widgets.dart';
import '../shell/app_shell.dart';
import '../shell/shell_menus.dart';
import 'app_destination.dart';

GoRouter createAppRouter(
  SettingsViewModel settings,
  DemoCatalog catalog, {
  RecordsViewModel? records,
  OriginalsViewModel? originals,
  ProcessingViewModel? processing,
  ReportsViewModel? reports,
  SyncViewModel? sync,
  AccountViewModel? account,
  DirectoryViewModel? directory,
  DirectoryViewModel? sampleDirectory,
  ValueNotifier<bool>? showDemo,
  String? initialLocation,
  GlobalKey<NavigatorState>? navigatorKey,
  SharingViewModel? sharing,
  UploadContextRepository? demoUploads,
  SupportDraftStore? supportDraftStore,
}) {
  var introductionOpen = false;
  final demoSignedIn = ValueNotifier(
    settings.preferences.uiSelections['demo.sign-in']?.contains('signed-in') ??
        false,
  );
  final supportStorage = supportDraftStore ?? SessionSupportDraftStore();
  final introductionStep = ValueNotifier<IntroductionStep?>(null);
  final homeKey = GlobalKey<SummaryHomeState>();
  final demoDiary = ValueNotifier<List<HomeMeasurement>>([]);
  late final GoRouter router;

  bool usingExample() => records == null || showDemo?.value == true;
  void closeHistory() {
    if (router.canPop()) {
      router.pop();
    } else {
      router.goNamed(AppDestination.summary.name);
    }
  }

  Future<void> confirmDirectoryLocation(BuildContext context) async {
    if (introductionOpen || !context.mounted) return;
    final path = router.routeInformationProvider.value.uri.path;
    if (!usingExample() &&
        (path == AppDestination.labs.path ||
            path == AppDestination.doctors.path)) {
      final locale = Localizations.localeOf(context);
      await DeviceAccessScope.of(context)
          .prepareLocationForSession(language: locale.languageCode);
    }
  }

  CalendarDate checklistToday() =>
      records?.today ??
      CalendarDate(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      );
  List<ChecklistEvidence> checklistEvidence() =>
      records == null || showDemo?.value == true
      ? [
          for (final r in catalog.results)
            if (r.current != null)
              ChecklistEvidence(
                name: r.name,
                date: demoCalendarDate(r.current!.date),
                isDemo: true,
                outsideRange: r.status == 'high' || r.status == 'low',
              ),
        ]
      : [
          for (final e in records.ofKind(RecordKind.result))
            ChecklistEvidence(
              name: (e.record as LabResult).name,
              date: (e.record as LabResult).date,
              indicatorId: (e.record as LabResult).coding?.indicatorId ?? '',
            ),
        ];

  Future<void> demoAccount(BuildContext context) async {
    final signedIn = demoSignedIn.value;
    final changed = signedIn
        ? await confirmSignOut(context, demo: true)
        : await showDemoSignIn(context);
    if (!changed) return;
    demoSignedIn.value = !signedIn;
    await settings.setUiSelection(
      'demo.sign-in',
      signedIn ? [] : ['signed-in'],
    );
  }

  Future<void> support(
    BuildContext context, [
    SupportRequest request = SupportRequest.general,
  ]) => showSupportDraft(
    context,
    example: usingExample(),
    storage: supportStorage,
    request: request,
    replyEmail: usingExample() ? '' : account?.session?.email ?? '',
  );

  List<String>? historyPreferences(String scope) =>
      settings.preferences.uiSelections['history.$scope'];

  void saveHistory(String scope, List<String> values) {
    final key = 'history.$scope';
    if (historyPreferences(scope)?.join('\u0000') == values.join('\u0000')) {
      return;
    }
    settings.setOrderedUiSelections({key: values});
  }

  Future<void> openOriginal(BuildContext context, String id) async {
    final l = AppLocalizations.of(context);
    final model = originals;
    if (model == null) return;
    try {
      final list = await model.repository.listOriginals(model.profileId);
      final item = list.where((o) => o.originalId == id).firstOrNull;
      if (!context.mounted) return;
      if (item != null) {
        await showOriginalPreview(
          context,
          model.repository,
          item,
          onExport: () => model.export(item),
        );
        return;
      }
    } catch (_) {
      // The local original can be missing on a device that received only records.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.originalsFailed)));
    }
  }

  void openSharing(HistoryPrintSnapshot snapshot) {
    closeHistory();
    router.goNamed(AppDestination.sharing.name, extra: snapshot);
  }

  Future<void> openCapture(BuildContext context, {bool diary = false}) {
    void suggestMeasurement(BuildContext context) =>
        support(context, SupportRequest.measurement);
    Widget diaryTrends(BuildContext context, List<HomeMeasurement> entries) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final series in homeDiarySeries(
              entries,
              AppLocalizations.of(context),
            ))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HomeDiaryPreview(series: series),
              ),
          ],
        );
    if (usingExample()) {
      return showDemoEventCapture(
        context,
        catalog,
        diary: diary,
        measurements: demoDiary.value,
        onSuggestMeasurement: suggestMeasurement,
        buildDiaryTrends: diaryTrends,
        onDemoMeasurements: (values) =>
            demoDiary.value = [...demoDiary.value, ...values],
      );
    }
    return showLocalEventCapture(
      context,
      records!,
      diary: diary,
      onSuggestMeasurement: suggestMeasurement,
      buildDiaryTrends: diaryTrends,
    );
  }

  Future<void> addManualResult(BuildContext context) async {
    final model = records;
    if (model == null || !context.mounted) return;
    final saved = await showLabVisitEditor(
      context,
      model,
      fromExample: usingExample(),
    );
    if (saved && context.mounted) {
      showDemo?.value = false;
      router.goNamed(AppDestination.results.name);
    }
  }

  void addAnalysis(BuildContext context) => showAddAnalysis(
    context,
    showOtherRecords: false,
    onManualEntry: records == null ? null : () => addManualResult(context),
  );

  bool canConfigureHome() {
    if (usingExample()) return true;
    final profile = records?.profile?.record as MedicalProfile?;
    return records!.entries.any(
          (entry) => !entry.deleted && entry.record is! MedicalProfile,
        ) ||
        (profile?.details?.events.isNotEmpty ?? false);
  }

  Future<void> startIntroduction(BuildContext context) async {
    if (introductionOpen) return;
    introductionOpen = true;
    final origin = router.routeInformationProvider.value.uri.toString();
    var startUpload = false, openedExample = false;
    final emptyHome = !canConfigureHome();
    try {
      await showAppIntroduction(
        context,
        onComplete: settings.completeIntroduction,
        onFinish: () => startUpload = true,
        emptyHome: emptyHome,
        onOpenStep: (step) async {
          final local = records != null && !showDemo!.value;
          switch (step) {
            case IntroductionStep.profile:
              if (local) {
                await showLocalProfileSection(
                  context,
                  records,
                  ProfileSection.base,
                );
              } else {
                await showDemoProfileSection(
                  context,
                  catalog,
                  ProfileSection.base,
                  onSaveAttempt: () async {
                    if (account != null) {
                      await router.push('/account');
                    } else if (context.mounted) {
                      await showUnavailable(
                        context,
                        AppLocalizations.of(context).signIn,
                      );
                    }
                  },
                );
              }
            case IntroductionStep.reports:
              await showAddAnalysis(
                context,
                showOtherRecords: false,
                onManualEntry: records == null
                    ? null
                    : () => addManualResult(context),
              );
            case IntroductionStep.summary:
              if (local && emptyHome) {
                openedExample = true;
                showDemo.value = true;
                await showHistory(context, catalog, export: exportReport);
              } else if (local && reports != null) {
                await Navigator.of(context, rootNavigator: true).push<void>(
                  MaterialPageRoute(
                    builder: (context) => Scaffold(
                      body: SafeArea(
                        child: ReportsPage(
                          model: reports,
                          onClose: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                  ),
                );
              } else {
                await showHistory(context, catalog, export: exportReport);
              }
            case IntroductionStep.dashboard:
              await homeKey.currentState?.openConfiguration();
            case IntroductionStep.diary:
              await openCapture(context, diary: true);
            case IntroductionStep.event:
              await openCapture(context);
            case IntroductionStep.appointment:
              await showReferenceSheet(
                context,
                AppLocalizations.of(context).sharingAccess,
                Text(AppLocalizations.of(context).tourShareBody),
                plainHeader: true,
              );
            default:
              break;
          }
        },
        onStepChanged: (step) {
          if (openedExample && step != IntroductionStep.summary) {
            openedExample = false;
            showDemo!.value = false;
          }
          introductionStep.value = step;
          router.goNamed(switch (step) {
            IntroductionStep.profile => AppDestination.profile.name,
            IntroductionStep.reports ||
            IntroductionStep.diary ||
            IntroductionStep.event => AppDestination.results.name,
            IntroductionStep.summary ||
            IntroductionStep.dashboard => AppDestination.summary.name,
            IntroductionStep.laboratories => AppDestination.labs.name,
            IntroductionStep.specialists => AppDestination.doctors.name,
            IntroductionStep.appointment => AppDestination.sharing.name,
          });
        },
      );
    } finally {
      introductionOpen = false;
      introductionStep.value = null;
      if (openedExample) showDemo!.value = false;
      if (context.mounted) {
        router.go(startUpload ? AppDestination.results.path : origin);
        if (startUpload) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              addAnalysis(context);
            }
          });
        }
      }
    }
  }

  Widget page(RecordsSection section, Widget demo) => records == null
      ? demo
      : ValueListenableBuilder<bool>(
          valueListenable: showDemo!,
          builder: (context, example, _) => example
              ? demo
              : section == RecordsSection.profile
              ? LocalProfilePage(
                  model: records,
                  catalog: catalog,
                  onDocuments: originals == null
                      ? null
                      : () => router.goNamed(AppDestination.documents.name),
                )
              : ListenableBuilder(
                  listenable: Listenable.merge([originals]),
                  builder: (context, _) => RecordsPage(
                    model: records,
                    section: section,
                    sync: sync,
                    onOpenReport: () => router.push('/history'),
                    onAddAnalysis: () => addAnalysis(context),
                    onAddEvent: () => openCapture(context),
                    onDiary: () => openCapture(context, diary: true),
                    onOpenSync: sync == null ? null : () => router.go('/sync'),
                    onOpenOriginals: originals == null
                        ? null
                        : () => router.goNamed(AppDestination.documents.name),
                    originals: originals?.originals ?? const [],
                    originalsLoading: originals?.busy == true,
                    originalsLoadFailed: originals?.listLoadFailed == true,
                    onReloadOriginals: originals?.load,
                    onOpenOriginal: originals == null
                        ? null
                        : (id) => openOriginal(context, id),
                    onReviewOriginal: processing == null
                        ? null
                        : (original) =>
                              showProcessing(context, processing, original),
                  ),
                ),
        );
  void toggleExample() {
    if (showDemo == null) return;
    showDemo.value = !showDemo.value;
    router.goNamed(AppDestination.summary.name);
  }

  Widget buildHome(BuildContext context) {
    final example = usingExample();
    final profile = records?.profile?.record as MedicalProfile?;
    final report = example || profile == null
        ? null
        : HealthReport.build(
            records!.entries,
            profile.id,
            ReportPeriod(CalendarDate(1, 1, 1), CalendarDate(9999, 12, 31)),
          );
    void history() => context.push('/history');
    void events() => openCapture(context);

    final classic = example
        ? SummaryPage(
            catalog: catalog,
            initialVisibleSystems: settings
                .preferences
                .uiSelections['summary.systems']
                ?.map(int.tryParse)
                .whereType<int>(),
            saveVisibleSystems: (ids) => settings.setUiSelection(
              'summary.systems',
              ids.map((id) => '$id'),
            ),
            onOpenSearchResult: (id) =>
                showResultDetails(context, catalog, catalog.result(id)),
            onOpenHistory: history,
            onPrintSystems: (ids) => context.push('/history', extra: ids),
            onAddEvent: events,
            onStartIntroduction: () => startIntroduction(context),
            compactHome: true,
            previewFormat:
                settings.preferences.uiSelections['home.classic.preview']
                        ?.contains(HomePreview.comparison.name) ==
                    true
                ? HomePreview.comparison
                : HomePreview.chart,
            onPreviewFormat: (format) async {
              final saved = await settings.setUiSelection(
                'home.classic.preview',
                [format.name],
              );
              if (!saved && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context).homeSettingsError,
                    ),
                  ),
                );
              }
            },
          )
        : RecordsPage(
            model: records!,
            section: RecordsSection.summary,
            onOpenReport: history,
          );

    return SummaryHome(
      key: homeKey,
      previewPersonal: switch (introductionStep.value) {
        IntroductionStep.summary => false,
        IntroductionStep.dashboard => true,
        _ => null,
      },
      loading: !example && records!.loading && !records.loaded,
      loadError: !example && !records!.loaded && records.error != null
          ? AppLocalizations.of(context).localLoadError
          : null,
      onReload: records?.load,
      settings: settings,
      classic: classic,
      example: example,
      hasData: canConfigureHome(),
      widgets: example
          ? demoHomeWidgets(context, catalog)
          : localHomeWidgets(context, report),
      specialCards: example
          ? demoHomeCards(catalog, history, events)
          : report != null
          ? localHomeCards(records!, events)
          : const {},
      diarySeries: homeDiarySeries(
        example ? demoDiary.value : report?.measurements ?? const [],
        AppLocalizations.of(context),
      ),
      onToggleExample: showDemo == null ? null : toggleExample,
      onOpenHistory: history,
      onProfile: () {
        if (!example && profile == null) {
          showRecordEditor(context, records!, RecordKind.profile);
        } else {
          router.goNamed(AppDestination.profile.name);
        }
      },
      onAddAnalysis: () => addAnalysis(context),
      onDiary: () => openCapture(context, diary: true),
      onEvent: events,
      onManualEntry: !example && profile != null
          ? () => addManualResult(context)
          : null,
      onOpenWidget: (item) {
        if (!example) {
          showHomeWidgetDetails(context, item, onOpenHistory: history);
        } else if (item.kind == HomeWidgetKind.metric) {
          showResultDetails(
            context,
            catalog,
            catalog.result(item.id.substring('metric:'.length)),
          );
        } else {
          final id = int.parse(item.id.substring('system:'.length));
          showSystemResults(
            context,
            catalog,
            catalog.systems.firstWhere((system) => system.id == id),
          );
        }
      },
    );
  }

  router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: initialLocation,
    restorationScopeId: 'app-router',
    routes: [
      if (account != null)
        GoRoute(
          path: '/account',
          builder: (context, state) => AccountPage(
            model: account,
            onClose: () => router.goNamed(AppDestination.settings.name),
            onOpenSync: () => router.go('/sync'),
          ),
        ),
      if (sync != null)
        GoRoute(
          path: '/sync',
          builder: (context, state) => SyncPage(
            model: sync,
            onClose: () => router.goNamed(AppDestination.summary.name),
          ),
        ),
      StatefulShellRoute.indexedStack(
        restorationScopeId: 'main-shell',
        builder: (context, state, shell) => DeviceAccessIntroduction(
          onReady: () async {
            if (usingExample() &&
                !settings.preferences.introductionCompleted &&
                settings.error != SettingsError.load) {
              await startIntroduction(context);
            }
            if (context.mounted) await confirmDirectoryLocation(context);
          },
          child: AppShell(
            navigationShell: shell,
            settings: settings,
            accountCaption: records == null
                ? null
                : ListenableBuilder(
                    listenable: Listenable.merge([records, showDemo!]),
                    builder: (context, _) {
                      final name =
                          (records.profile?.record as MedicalProfile?)?.name;
                      if (!showDemo.value && name == null) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        showDemo.value
                            ? AppLocalizations.of(context).guestCaption
                            : name!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5),
                      );
                    },
                  ),
            onDirectoryOpened: () => confirmDirectoryLocation(context),
            onAdd: () => addAnalysis(context),
            onEvent: () => openCapture(context),
            onDiary: () => openCapture(context, diary: true),
            onSupport: () => support(context),
            onHistory: () => router.push('/history'),
            accountActions: ListenableBuilder(
              listenable: Listenable.merge([account, showDemo, demoSignedIn]),
              builder: (context, _) {
                final l = AppLocalizations.of(context);
                final example = usingExample();
                final signedIn = example
                    ? demoSignedIn.value
                    : account?.session != null;
                return ShellProfileMenu(
                  onProfile: () => shell.goBranch(4),
                  accountLabel: signedIn
                      ? (example ? l.demoLogout : l.accountLogout)
                      : l.accountLogin,
                  signOut: signedIn,
                  onAccount: example
                      ? () => demoAccount(context)
                      : account == null || account.busy
                      ? null
                      : () async {
                          if (account.session == null) {
                            await router.push('/account');
                          } else if (await confirmSignOut(context)) {
                            await account.logout();
                            if (account.error != null) {
                              await router.push('/account');
                            }
                          }
                        },
                );
              },
            ),
            onToggleExample: records == null ? null : toggleExample,
            showingExample: showDemo,
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.summary.path,
                name: AppDestination.summary.name,
                builder: (context, state) => ListenableBuilder(
                  listenable: Listenable.merge([
                    settings,
                    showDemo,
                    records,
                    demoDiary,
                    introductionStep,
                  ]),
                  builder: (context, _) => buildHome(context),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.results.path,
                name: AppDestination.results.name,
                builder: (context, state) => page(
                  RecordsSection.results,
                  DocumentsPage(
                    catalog: catalog,
                    contextRepository: demoUploads,
                    contextProfileId: 'synthetic-preview',
                    onAddEvent: () => showDemoEventCapture(context, catalog),
                    onDiary: () => openCapture(context, diary: true),
                    onAdd: () => addAnalysis(context),
                    showDemoNotice: records == null,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.labs.path,
                name: AppDestination.labs.name,
                builder: (context, state) => ListenableBuilder(
                  listenable: Listenable.merge([showDemo]),
                  builder: (context, _) => DirectoryPage(
                    key: ValueKey(showDemo?.value),
                    model: showDemo?.value == true
                        ? sampleDirectory
                        : directory,
                    demoLabs: showDemo?.value == true,
                    requestLocationOnOpen: false,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.doctors.path,
                name: AppDestination.doctors.name,
                builder: (context, state) => ListenableBuilder(
                  listenable: Listenable.merge([showDemo]),
                  builder: (context, _) => DirectoryPage(
                    key: ValueKey(showDemo?.value),
                    demoAppointments: showDemo?.value == true,
                    doctors: true,
                    model: showDemo?.value == true
                        ? sampleDirectory
                        : directory,
                    loadChecklists: loadVisitChecklists,
                    today: checklistToday,
                    checklistEvidence: checklistEvidence,
                    onShare: () => context.go('/sharing'),
                    onFindTests: (ids, query) {
                      final active = showDemo?.value == true
                          ? sampleDirectory
                          : directory;
                      active?.addRequestedTests(ids, query);
                      context.go('/labs');
                    },
                    requestLocationOnOpen: false,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.profile.path,
                name: AppDestination.profile.name,
                builder: (context, state) => page(
                  RecordsSection.profile,
                  ProfilePage(
                    catalog: catalog,
                    onPreviewSave: () async {
                      if (account != null) {
                        await router.push('/account');
                      } else if (context.mounted) {
                        await showUnavailable(
                          context,
                          AppLocalizations.of(context).signIn,
                        );
                      }
                    },
                    onAddEvent: () => showDemoEventCapture(context, catalog),
                    onDiary: () => openCapture(context, diary: true),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.sharing.path,
                name: AppDestination.sharing.name,
                builder: (context, state) => SharingPage(
                  catalog: catalog,
                  model: sharing,
                  snapshot: state.extra is HistoryPrintSnapshot
                      ? state.extra as HistoryPrintSnapshot
                      : null,
                  history: (context) => demoHistoryData(context, catalog),
                  exportPdf: exportHistoryPdf,
                  onOpenSettings: () =>
                      router.goNamed(AppDestination.settings.name),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppDestination.settings.path,
                name: AppDestination.settings.name,
                builder: (context, state) => ListenableBuilder(
                  listenable: Listenable.merge([
                    showDemo,
                    records,
                    demoSignedIn,
                  ]),
                  builder: (context, _) => SettingsPage(
                    viewModel: settings,
                    onConfigureHome: !canConfigureHome()
                        ? null
                        : () {
                            router.goNamed(AppDestination.summary.name);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              homeKey.currentState?.openConfiguration(
                                switchToPersonal: true,
                              );
                            });
                          },
                    demoMode: records == null,
                    accessToMine: sharing == null
                        ? null
                        : DemoAccessList(model: sharing, incoming: false),
                    sharedWithMe: sharing == null
                        ? null
                        : !demoSignedIn.value
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)
                                    .demoLoginSharedPrompt,
                              ),
                              TextButton(
                                onPressed: () => demoAccount(context),
                                child: Text(
                                  AppLocalizations.of(context).demoLogin,
                                ),
                              ),
                            ],
                          )
                        : DemoAccessList(
                            model: sharing,
                            incoming: true,
                            onOpen: (entry) =>
                                Navigator.of(context, rootNavigator: true).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) => ReadOnlySharedPage(
                                      data: demoHistoryData(context, catalog),
                                      today: sharing.today,
                                      subject: entry.name,
                                      profileInfo: ReadOnlyProfileInfo(
                                        name: entry.name,
                                        birthDate:
                                            catalog.profile['dob']
                                                ?.toString() ??
                                            '',
                                        height:
                                            catalog.profile['h']?.toString() ??
                                            '',
                                        city:
                                            catalog.profile['city']
                                                ?.toString() ??
                                            '',
                                      ),
                                      exportPdf: exportHistoryPdf,
                                    ),
                                  ),
                                ),
                          ),
                    onStartIntroduction: () => startIntroduction(context),
                    onSupport: () => support(context),
                    onRequestDeletion: () =>
                        support(context, SupportRequest.deleteData),
                    onOpenSharing: () =>
                        router.goNamed(AppDestination.sharing.name),
                    exampleSignedIn: usingExample() ? demoSignedIn.value : null,
                    onOpenAccount: usingExample()
                        ? () => demoAccount(context)
                        : account == null
                        ? null
                        : () => router.go('/account'),
                    onClose: () => context.goNamed(AppDestination.summary.name),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => Scaffold(
          body: SafeArea(
            child: reports == null
                ? DemoHistoryPage(
                    catalog: catalog,
                    export: exportReport,
                    exportPdf: exportHistoryPdf,
                    selectedSystemIds: state.extra is Set<int>
                        ? state.extra as Set<int>
                        : null,
                    onClose: closeHistory,
                    onShareReport: openSharing,
                    historyPreferences: historyPreferences('example'),
                    saveHistoryPreferences: (values) =>
                        saveHistory('example', values),
                  )
                : ValueListenableBuilder<bool>(
                    valueListenable: showDemo!,
                    builder: (context, example, _) => example
                        ? DemoHistoryPage(
                            catalog: catalog,
                            export: exportReport,
                            exportPdf: exportHistoryPdf,
                            selectedSystemIds: state.extra is Set<int>
                                ? state.extra as Set<int>
                                : null,
                            onClose: closeHistory,
                            onShareReport: openSharing,
                            historyPreferences: historyPreferences('example'),
                            saveHistoryPreferences: (values) =>
                                saveHistory('example', values),
                          )
                        : ReportsPage(
                            model: reports,
                            onClose: closeHistory,
                            onShareReport: openSharing,
                            onAddAnalysis: () => addAnalysis(context),
                            onOpenOriginal: originals == null
                                ? null
                                : openOriginal,
                            historyPreferences: historyPreferences('local'),
                            saveHistoryPreferences: (values) =>
                                saveHistory('local', values),
                            exportPdf: exportHistoryPdf,
                          ),
                  ),
          ),
        ),
      ),
      GoRoute(
        path: AppDestination.documents.path,
        name: AppDestination.documents.name,
        redirect: originals == null
            ? (context, state) => AppDestination.results.path
            : null,
        builder: (context, state) => OriginalsPage(
          model: originals!,
          processing: processing,
          onRemoved: records?.notifyUploadContextsChanged,
          onClose: () => router.goNamed(AppDestination.results.name),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: Center(
          child: FilledButton(
            onPressed: () => context.goNamed(AppDestination.summary.name),
            child: Text(AppLocalizations.of(context).returnToSummary),
          ),
        ),
      ),
    ),
  );
  return router;
}
