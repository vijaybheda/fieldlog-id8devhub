import 'package:bloc/bloc.dart';
import 'package:field_log/core/connectivity/demo_connectivity_service.dart';
import 'package:field_log/features/visits/domain/entities/sync_endpoint_mode.dart';
import 'package:field_log/features/visits/domain/repositories/sync_endpoint_settings.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';

class DemoNetworkCubit extends Cubit<DemoNetworkMode> {
  DemoNetworkCubit({
    required DemoConnectivityService connectivity,
    required SyncEndpointSettings settings,
    required VisitRepository repository,
  }) : _connectivity = connectivity,
       _settings = settings,
       _repository = repository,
       super(DemoNetworkMode.auto);

  final DemoConnectivityService _connectivity;
  final SyncEndpointSettings _settings;
  final VisitRepository _repository;

  Future<void> select(DemoNetworkMode mode) async {
    await _connectivity.setMode(mode);
    await _settings.setMode(
      mode == DemoNetworkMode.flaky
          ? SyncEndpointMode.flaky
          : SyncEndpointMode.healthy,
    );
    emit(mode);
    if (mode != DemoNetworkMode.offline) {
      await _repository.requestSync(force: true);
    }
  }
}
