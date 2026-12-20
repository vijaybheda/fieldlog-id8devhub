import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:field_log/features/visits/domain/entities/sync_endpoint_mode.dart';
import 'package:field_log/features/visits/domain/repositories/sync_endpoint_settings.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';

class SyncEndpointCubit extends Cubit<SyncEndpointMode> {
  SyncEndpointCubit({
    required SyncEndpointSettings settings,
    required VisitRepository repository,
  }) : _settings = settings,
       _repository = repository,
       super(SyncEndpointMode.healthy) {
    unawaited(_load());
  }

  final SyncEndpointSettings _settings;
  final VisitRepository _repository;

  Future<void> _load() async {
    emit(await _settings.getMode());
  }

  Future<void> select(SyncEndpointMode mode) async {
    await _settings.setMode(mode);
    emit(mode);
    await _repository.requestSync(force: true);
  }
}
