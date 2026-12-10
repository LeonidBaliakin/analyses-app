import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:medical_domain/medical_domain.dart';
import 'package:uuid/uuid.dart';

import 'app/health_app.dart';
import 'data/preferences/shared_preferences_repository.dart';
import 'data/records/open_records.dart';
import 'features/records/records.dart';
import 'features/documents/documents.dart';
import 'data/documents/documents_http_gateway.dart';
import 'data/documents/export_original.dart';
import 'data/processing/local_engine.dart';
import 'data/processing/remote_engine.dart';
import 'features/processing/processing.dart';
import 'features/reports/reports.dart';
import 'features/sync/sync.dart';
import 'data/sync/http_sync_gateway.dart';
import 'features/account/account.dart';
import 'data/account/http_account_gateway.dart';
import 'data/account/firebase_android_push.dart';
import 'data/account/session_storage.dart';

import 'package:flutter/foundation.dart';

import 'data/reports/export_report.dart';
import 'data/device_access/plugin_device_access.dart';
import 'data/device_access/photon_address_lookup.dart';
import 'data/preferences/location_repository.dart';
import 'features/device_access/device_access.dart';
import 'features/settings/settings.dart';
import 'presentation/demo_catalog.dart';

import 'package:provider_directory/provider_directory.dart';

import 'features/directory/directory.dart';
import 'data/directory/open_directory_url.dart';
import 'data/directory/catalog_repository.dart';
import 'data/directory/directory_endpoint.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  final settings = SettingsViewModel(
    repository: SharedPreferencesRepository(preferences),
    exampleContactsStore: PreferencesExampleContactsStore(preferences),
  );
  await settings.load();
  final catalog = await DemoCatalog.load();
  final deviceGateway = PluginDeviceAccess();
  final deviceAccess = DeviceAccessViewModel(
    gateway: deviceGateway,
    addressLookup: PhotonAddressLookup(
      client: http.Client(),
      endpoint: Uri.parse(
        const String.fromEnvironment(
          'ADDRESS_LOOKUP_URL',
          defaultValue: 'https://photon.komoot.io/',
        ),
      ),
    ),
    locationRepository: SharedPreferencesLocationRepository(preferences),
  );
  await deviceAccess.restoreLocation();
  await deviceAccess.recoverAttachments();
  final database = openRecordsDatabase();
  final records = RecordsViewModel(
    repository: database,
    newId: const Uuid().v4,
    clock: DateTime.now,
  );
  await records.load();
  final originals = OriginalsViewModel(
    repository: database,
    profileId: RecordsViewModel.profileId,
    newId: const Uuid().v4,
    clock: DateTime.now,
    device: deviceGateway,
    saveCopy: exportOriginal,
    acceptLocalAnalysis: (original, bytes, name) async {
      await database.importAnalysisOriginal(
        original,
        bytes,
        MedicalProfile(id: original.profileId, name: name),
      );
      await records.load();
    },
    gatewayFactory: (endpoint, token) =>
        DocumentsHttpGateway(endpoint: endpoint, token: token),
    processingFactory: (gateway) => gateway is DocumentsHttpGateway
        ? RemoteProcessingEngine(
            endpoint: gateway.endpoint,
            token: gateway.token,
            profileId: RecordsViewModel.profileId,
            accountOwnerId: gateway.accountOwnerId,
          )
        : null,
  );
  final processing = ProcessingViewModel(
    repository: database,
    originals: database,
    local: createLocalProcessingEngine(),
    server: () => originals.processingEngine,
    serverOriginalReady: (o) =>
        originals.isCurrentDestination(o) &&
        originals.originals.any(
          (current) =>
              current.originalId == o.originalId &&
              current.cloudState.name == 'ready',
        ),
    newId: const Uuid().v4,
    onConfirmed: records.load,
  );
  final reports = ReportsViewModel(
    records: records,
    clock: DateTime.now,
    export: exportReport,
    canExport: canExportReportFile,
    copy: (text) => Clipboard.setData(ClipboardData(text: text)),
  );
  final sync = SyncViewModel(
    store: database,
    profileId: RecordsViewModel.profileId,
    newId: const Uuid().v4,
    clock: DateTime.now,
    changes: records,
    gatewayFactory: (uri, token) => HttpSyncGateway(
      endpoint: uri,
      token: token,
      profileId: RecordsViewModel.profileId,
    ),
    onChanged: records.load,
  );
  await sync.refresh();
  const configuredApi = String.fromEnvironment('CLOUD_API_URL');
  final endpoint = Uri.parse(
    configuredApi.isNotEmpty
        ? configuredApi
        : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:18088/'
        : kIsWeb
        ? '${Uri.base.scheme}://${Uri.base.host}:18088/'
        : 'http://127.0.0.1:18088/',
  );
  final account = AccountViewModel(
    endpoint: endpoint,
    gatewayFactory: (uri, token) => HttpAccountGateway(uri, token: token),
    storage: const DeviceSessionStorage(),
    androidPush: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? FirebaseAndroidPush(endpoint, preferences)
        : null,
    onDisconnect: () {
      sync.disconnect();
      originals.disconnect();
    },
    onConnect: (session) async {
      final connected = await sync.connect(endpoint.toString(), session.token);
      if (!connected) return false;
      originals.connect(
        DocumentsHttpGateway(
          endpoint: endpoint,
          token: session.token,
          accountOwnerId: session.ownerId,
        ),
      );
      return true;
    },
  );
  final directoryUri = directoryEndpoint(
    configuredUrl: const String.fromEnvironment('PROVIDER_DIRECTORY_URL'),
    development: kDebugMode,
    web: kIsWeb,
    android: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
    page: Uri.base,
  );
  final directoryRepository = directoryUri == null
      ? null
      : DirectoryCatalogRepository(
          client: http.Client(),
          preferences: preferences,
          endpoint: directoryUri,
        );
  final directory = DirectoryViewModel(
    catalog: bundledDirectory(),
    openUrl: openDirectoryUrl,
    loadCachedCatalog: directoryRepository?.cached,
    refreshCatalog: directoryRepository?.refresh,
  );
  runApp(
    HealthApp(
      supportDraftStore: PreferencesSupportDraftStore(preferences),
      exampleLocationRepository: SharedPreferencesLocationRepository.example(
        preferences,
      ),
      settings: settings,
      catalog: catalog,
      deviceAccess: deviceAccess,
      records: records,
      originals: originals,
      processing: processing,
      reports: reports,
      sync: sync,
      account: account,
      directory: directory,
    ),
  );
  // Restoring a session must not delay or block opening local medical records.
  unawaited(originals.load());
  unawaited(account.restore());
  if (directoryRepository != null) unawaited(directory.refresh());
}
