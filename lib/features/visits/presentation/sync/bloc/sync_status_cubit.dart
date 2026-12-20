import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:clock/clock.dart';
import 'package:field_log/core/connectivity/connectivity_service.dart';
import 'package:field_log/features/visits/data/local/visits_dao.dart';
import 'package:field_log/features/visits/data/sync/visit_sync_engine.dart';
import 'package:field_log/features/visits/domain/entities/sync_activity.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_status_state.dart';

class SyncStatusCubit extends Cubit<SyncBannerState> {
  SyncStatusCubit({
    required VisitSyncEngine engine,
    required ConnectivityService connectivity,
    required VisitRepository repository,
    required VisitsDao dao,
  }) : _engine = engine,
       _connectivity = connectivity,
       _repository = repository,
       _dao = dao,
       super(const SyncBannerHidden()) {
    _subscriptions.add(_engine.activity.listen(_onActivity));
    _subscriptions.add(
      _connectivity.onConnectionChanged.listen((_) => _refresh()),
    );
    _subscriptions.add(
      _repository.watchSyncCounts().listen((counts) {
        _latestCounts = counts;
        unawaited(_refresh());
      }),
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
    unawaited(_refresh());
  }

  final VisitSyncEngine _engine;
  final ConnectivityService _connectivity;
  final VisitRepository _repository;
  final VisitsDao _dao;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  late final Timer _ticker;
  ({int pending, int failed}) _latestCounts = (pending: 0, failed: 0);

  void _onActivity(SyncActivity activity) {
    if (activity is SyncActivityRunning) {
      emit(SyncBannerSyncing(done: activity.done, total: activity.total));
    } else {
      unawaited(_refresh());
    }
  }

  Future<void> retryNow() {
    return _repository.requestSync(force: true);
  }

  Future<void> _refresh() async {
    final online = await _connectivity.hasConnection;
    final counts = _latestCounts;
    final unsynced = counts.pending + counts.failed;
    if (unsynced == 0) {
      emit(const SyncBannerAllSynced());
      return;
    }
    if (!online) {
      emit(SyncBannerOffline(unsyncedCount: unsynced));
      return;
    }
    if (counts.failed > 0) {
      final next = await _dao.earliestNextAttempt();
      if (next != null) {
        final remaining = next.difference(clock.now()).inSeconds.clamp(0, 9999);
        emit(
          SyncBannerRetryScheduled(
            failedCount: counts.failed,
            secondsRemaining: remaining,
          ),
        );
        return;
      }
    }
    emit(const SyncBannerHidden());
  }

  @override
  Future<void> close() {
    _ticker.cancel();
    for (final sub in _subscriptions) {
      unawaited(sub.cancel());
    }
    return super.close();
  }
}
