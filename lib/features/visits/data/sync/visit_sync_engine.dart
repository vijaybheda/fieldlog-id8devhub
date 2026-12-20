import 'dart:async';

import 'package:clock/clock.dart';
import 'package:field_log/core/connectivity/connectivity_service.dart';
import 'package:field_log/core/logging/app_logger.dart';
import 'package:field_log/features/visits/data/local/visits_dao.dart';
import 'package:field_log/features/visits/data/remote/visit_sync_api.dart';
import 'package:field_log/features/visits/data/sync/sync_failure.dart';
import 'package:field_log/features/visits/domain/entities/sync_activity.dart';
import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';
import 'package:field_log/features/visits/domain/sync/retry_policy.dart';

class VisitSyncEngine {
  VisitSyncEngine({
    required VisitsDao dao,
    required VisitSyncApi api,
    required ConnectivityService connectivity,
    required RetryPolicy retryPolicy,
    required AppLogger logger,
  }) : _dao = dao,
       _api = api,
       _connectivity = connectivity,
       _retryPolicy = retryPolicy,
       _logger = logger;

  final VisitsDao _dao;
  final VisitSyncApi _api;
  final ConnectivityService _connectivity;
  final RetryPolicy _retryPolicy;
  final AppLogger _logger;

  final _activityController = StreamController<SyncActivity>.broadcast();

  Future<void>? _running;
  var _runAgain = false;
  Timer? _retryTimer;
  static const _uploadTimeout = Duration(seconds: 8);

  Stream<SyncActivity> get activity => _activityController.stream;

  Future<void> initialize() async {
    await _dao.recoverSyncingToPending();
    unawaited(requestSync(force: true));
  }

  Future<void> requestSync({bool force = false}) {
    _running ??= _drain(force: force).whenComplete(() {
      _running = null;
      if (_runAgain) {
        _runAgain = false;
        unawaited(requestSync(force: force));
      } else {
        _activityController.add(const SyncActivityIdle());
        unawaited(_armRetryTimer());
      }
    });
    return _running!;
  }

  Future<void> _drain({required bool force}) async {
    await _dao.recoverSyncingToPending();

    if (!await _connectivity.hasConnection) {
      _logger.i('Sync paused: offline');
      return;
    }

    final due = await _dao.getDueForSync(force: force, now: clock.now());
    if (due.isEmpty) {
      return;
    }

    _activityController.add(SyncActivityRunning(done: 0, total: due.length));

    var done = 0;
    for (final visit in due) {
      if (!await _connectivity.hasConnection) {
        _logger.i('Sync stopped mid-pass: offline');
        break;
      }

      final marked = await _dao.markSyncing(visit.id);
      if (!marked) {
        continue;
      }

      try {
        final syncedAt = await _api.upload(visit).timeout(_uploadTimeout);
        await _dao.markSynced(visit.id, syncedAt);
      } on TimeoutException {
        await _onFailure(visit.id, visit.attempts, SyncFailureKind.timeout);
      } on SyncFailure catch (e) {
        await _onFailure(visit.id, visit.attempts, e.kind);
      } on Object catch (e, st) {
        _logger.e('Unexpected sync error', error: e, stackTrace: st);
        await _onFailure(visit.id, visit.attempts, SyncFailureKind.server);
      }

      done++;
      _activityController.add(
        SyncActivityRunning(done: done, total: due.length),
      );
    }
  }

  Future<void> _onFailure(
    String id,
    int previousAttempts,
    SyncFailureKind kind,
  ) async {
    if (kind == SyncFailureKind.rejected) {
      await _dao.markFailed(
        id: id,
        kind: kind,
        attempts: previousAttempts + 1,
        nextAttemptAt: null,
      );
      return;
    }

    if (!await _connectivity.hasConnection) {
      await _dao.markFailed(
        id: id,
        kind: SyncFailureKind.network,
        attempts: previousAttempts,
        nextAttemptAt: null,
      );
      return;
    }

    final attempts = previousAttempts + 1;
    final next = _retryPolicy.scheduleNext(attempts);
    await _dao.markFailed(
      id: id,
      kind: kind,
      attempts: attempts,
      nextAttemptAt: next,
    );
  }

  Future<void> _armRetryTimer() async {
    _retryTimer?.cancel();
    final next = await _dao.earliestNextAttempt();
    if (next == null) {
      return;
    }
    final delay = next.difference(clock.now());
    if (delay.isNegative) {
      unawaited(requestSync());
      return;
    }
    _retryTimer = Timer(delay, () => unawaited(requestSync()));
  }

  void dispose() {
    _retryTimer?.cancel();
    unawaited(_activityController.close());
  }
}
