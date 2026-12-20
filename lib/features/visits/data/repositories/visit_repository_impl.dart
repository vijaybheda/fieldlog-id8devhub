import 'package:clock/clock.dart';
import 'package:field_log/core/extensions/date_time_x.dart';
import 'package:field_log/features/visits/data/local/visits_dao.dart';
import 'package:field_log/features/visits/data/photos/visit_photo_store.dart';
import 'package:field_log/features/visits/data/sync/visit_sync_engine.dart';
import 'package:field_log/features/visits/domain/entities/shop_name.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/entities/visit_note.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:uuid/uuid.dart';

class VisitRepositoryImpl implements VisitRepository {
  VisitRepositoryImpl({
    required VisitsDao dao,
    required VisitSyncEngine syncEngine,
    VisitPhotoStore? photoStore,
    Uuid? uuid,
  }) : _dao = dao,
       _syncEngine = syncEngine,
       _photoStore = photoStore ?? VisitPhotoStore(),
       _uuid = uuid ?? const Uuid();

  final VisitsDao _dao;
  final VisitSyncEngine _syncEngine;
  final VisitPhotoStore _photoStore;
  final Uuid _uuid;

  @override
  Stream<List<Visit>> watchVisitsForDay(DateTime localDay) =>
      _dao.watchVisitsForDay(localDay);

  @override
  Stream<int> watchEarlierUnsyncedCount(DateTime localDay) =>
      _dao.watchEarlierUnsyncedCount(localDay);

  @override
  Stream<({int pending, int failed})> watchSyncCounts() =>
      _dao.watchSyncCounts();

  @override
  Future<Visit?> getVisit(String id) => _dao.getById(id);

  @override
  Future<void> addVisit({
    required ShopName shopName,
    required VisitOutcome outcome,
    required DateTime visitDate,
    VisitNote? note,
    List<String> photoPaths = const [],
  }) async {
    final now = clock.now().toUtc();
    final visit = Visit(
      id: _uuid.v4(),
      shopName: shopName,
      outcome: outcome,
      note: note,
      createdAt: now,
      updatedAt: now,
      visitDate: visitDate.startOfLocalDay.toUtc(),
      photoPaths: photoPaths,
      syncStatus: SyncStatus.pending,
      attempts: 0,
    );
    await _dao.insertVisit(visit);
    await _syncEngine.requestSync();
  }

  @override
  Future<void> updateVisit(Visit visit) async {
    final updated = visit.copyWith(
      updatedAt: clock.now().toUtc(),
      syncStatus: SyncStatus.pending,
      attempts: 0,
      clearNextAttemptAt: true,
      clearLastFailure: true,
      clearSyncedAt: true,
    );
    await _dao.insertVisit(updated);
    await _syncEngine.requestSync();
  }

  @override
  Future<void> deleteVisit(String visitId) async {
    final existing = await _dao.getById(visitId);
    if (existing != null) {
      await _photoStore.deleteAll(existing.photoPaths);
    }
    await _dao.deleteVisit(visitId);
  }

  @override
  Future<void> requestSync({bool force = false}) =>
      _syncEngine.requestSync(force: force);

  @override
  Future<void> retryVisit(String visitId) async {
    await _dao.forceRetryNow(visitId);
    await _syncEngine.requestSync(force: true);
  }
}
