import 'package:field_log/features/visits/domain/entities/sync_endpoint_mode.dart';

abstract class SyncEndpointSettings {
  Stream<SyncEndpointMode> watchMode();

  Future<SyncEndpointMode> getMode();

  Future<void> setMode(SyncEndpointMode mode);
}
