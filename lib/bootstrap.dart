import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:field_log/app.dart';
import 'package:field_log/core/config/backend_config.dart';
import 'package:field_log/core/connectivity/connectivity_service.dart';
import 'package:field_log/core/connectivity/demo_connectivity_service.dart';
import 'package:field_log/core/logging/app_logger.dart';
import 'package:field_log/core/storage/file_auth_local_storage.dart';
import 'package:field_log/features/visits/data/local/visits_dao.dart';
import 'package:field_log/features/visits/data/local/visits_database.dart';
import 'package:field_log/features/visits/data/remote/fake_visit_sync_api.dart';
import 'package:field_log/features/visits/data/remote/stub_server_store.dart';
import 'package:field_log/features/visits/data/remote/supabase_visit_sync_api.dart';
import 'package:field_log/features/visits/data/remote/visit_sync_api.dart';
import 'package:field_log/features/visits/data/repositories/sync_endpoint_settings_impl.dart';
import 'package:field_log/features/visits/data/repositories/visit_repository_impl.dart';
import 'package:field_log/features/visits/data/sync/visit_sync_engine.dart';
import 'package:field_log/features/visits/domain/repositories/sync_endpoint_settings.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_log/features/visits/domain/sync/retry_policy.dart';

class AppDependencies {
  AppDependencies({
    required this.logger,
    required this.database,
    required this.dao,
    required this.connectivity,
    required this.syncEngine,
    required this.visitRepository,
    required this.syncEndpointSettings,
    required this.liveBackend,
    required this.demoConnectivity,
  });

  final AppLogger logger;
  final VisitsDatabase database;
  final VisitsDao dao;
  final ConnectivityService connectivity;
  final VisitSyncEngine syncEngine;
  final VisitRepository visitRepository;
  final SyncEndpointSettings syncEndpointSettings;
  final bool liveBackend;
  final DemoConnectivityService? demoConnectivity;

  StreamSubscription<bool>? _connectivitySub;

  Future<void> initialize() async {
    if (demoConnectivity != null) {
      demoConnectivity!.startListening();
    } else {
      (connectivity as PlatformConnectivityService).startListening();
    }
    _connectivitySub = connectivity.onConnectionChanged.listen((online) {
      if (online) {
        unawaited(syncEngine.requestSync(force: true));
      }
    });
    await syncEngine.initialize();
  }

  Future<void> dispose() async {
    await _connectivitySub?.cancel();
    if (demoConnectivity != null) {
      await demoConnectivity!.dispose();
    } else if (connectivity is PlatformConnectivityService) {
      await (connectivity as PlatformConnectivityService).dispose();
    }
    await database.close();
  }
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final logger = AppLogger();
  FlutterError.onError = (details) {
    logger.e(
      'Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    logger.e('Platform error', error: error, stackTrace: stack);
    return true;
  };

  final database = VisitsDatabase.open();
  final dao = VisitsDao(database);
  final endpointSettings = SyncEndpointSettingsImpl();
  await endpointSettings.getMode();

  var liveBackend = BackendConfig.isConfigured;
  late final VisitSyncApi api;
  if (liveBackend) {
    try {
      await Supabase.initialize(
        url: BackendConfig.supabaseUrl,
        publishableKey: BackendConfig.supabaseAnonKey,
        authOptions: FlutterAuthClientOptions(
          localStorage: FileAuthLocalStorage(),
          detectSessionInUri: false,
        ),
      );
      if (Supabase.instance.client.auth.currentSession == null) {
        await Supabase.instance.client.auth.signInAnonymously();
      }
      api = SupabaseVisitSyncApi();
      logger.i('Sync backend: Supabase');
    } on Object catch (error, stackTrace) {
      logger.e(
        'Supabase init failed; falling back to local stub',
        error: error,
        stackTrace: stackTrace,
      );
      liveBackend = false;
      api = FakeVisitSyncApi(
        store: StubServerStore(),
        endpointSettings: endpointSettings,
      );
    }
  } else {
    api = FakeVisitSyncApi(
      store: StubServerStore(),
      endpointSettings: endpointSettings,
    );
    logger.i('Sync backend: local stub');
  }

  final platformConnectivity = PlatformConnectivityService();
  final DemoConnectivityService? demoConnectivity = liveBackend
      ? null
      : DemoConnectivityService(platformConnectivity);
  final ConnectivityService connectivity =
      demoConnectivity ?? platformConnectivity;
  if (liveBackend) {
    platformConnectivity.startListening();
  }
  final syncEngine = VisitSyncEngine(
    dao: dao,
    api: api,
    connectivity: connectivity,
    retryPolicy: RetryPolicy(),
    logger: logger,
  );
  final visitRepository = VisitRepositoryImpl(dao: dao, syncEngine: syncEngine);

  final deps = AppDependencies(
    logger: logger,
    database: database,
    dao: dao,
    connectivity: connectivity,
    syncEngine: syncEngine,
    visitRepository: visitRepository,
    syncEndpointSettings: endpointSettings,
    liveBackend: liveBackend,
    demoConnectivity: demoConnectivity,
  );
  await deps.initialize();

  runApp(FieldLogApp(dependencies: deps));
}
