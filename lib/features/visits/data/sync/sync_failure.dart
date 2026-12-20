import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';

class SyncFailure implements Exception {
  SyncFailure(this.kind, [this.message]);

  final SyncFailureKind kind;
  final String? message;
}
