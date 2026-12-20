import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:field_log/core/extensions/date_time_x.dart';
import 'package:field_log/features/visits/data/local/visit_row_mapper.dart';
import 'package:field_log/features/visits/data/local/visits_database.dart';
import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';

class VisitsDao {
  VisitsDao(this._db);

  final VisitsDatabase _db;

  Stream<List<Visit>> watchVisitsForDay(DateTime localDay) {
    final range = localDay.localDayUtcRange();
    final query = _db.select(_db.visitEntries)
      ..where(
        (t) =>
            t.visitDate.isBiggerOrEqualValue(range.start) &
            t.visitDate.isSmallerThanValue(range.end),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(visitFromRow).toList());
  }

  Stream<int> watchEarlierUnsyncedCount(DateTime localDay) {
    final startOfDay = localDay.startOfLocalDay.toUtc();
    return (_db.select(_db.visitEntries)..where(
          (t) =>
              t.visitDate.isSmallerThanValue(startOfDay) &
              t.syncStatus.equals(SyncStatus.synced.storageName).not(),
        ))
        .watch()
        .map((rows) => rows.length);
  }

  Stream<({int pending, int failed})> watchSyncCounts() {
    return _db.select(_db.visitEntries).watch().map((rows) {
      var pending = 0;
      var failed = 0;
      for (final row in rows) {
        final status = syncStatusFromStorage(row.syncStatus);
        if (status == SyncStatus.pending) {
          pending++;
        } else if (status == SyncStatus.failed) {
          failed++;
        }
      }
      return (pending: pending, failed: failed);
    });
  }

  Future<void> insertVisit(Visit visit) {
    return _db
        .into(_db.visitEntries)
        .insertOnConflictUpdate(visitToCompanion(visit));
  }

  Future<List<Visit>> getDueForSync({
    required bool force,
    required DateTime now,
  }) {
    final pending = SyncStatus.pending.storageName;
    final failed = SyncStatus.failed.storageName;

    final query = _db.select(_db.visitEntries)
      ..where((t) {
        final pendingDue = t.syncStatus.equals(pending);
        final failedDue =
            t.syncStatus.equals(failed) &
            (force
                ? const Constant(true)
                : t.nextAttemptAt.isSmallerOrEqualValue(now));
        return pendingDue | failedDue;
      })
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]);
    return query.get().then((rows) => rows.map(visitFromRow).toList());
  }

  Future<int> recoverSyncingToPending() {
    return (_db.update(
      _db.visitEntries,
    )..where((t) => t.syncStatus.equals(SyncStatus.syncing.storageName))).write(
      VisitEntriesCompanion(syncStatus: Value(SyncStatus.pending.storageName)),
    );
  }

  Future<bool> markSyncing(String id) async {
    final updated =
        await (_db.update(_db.visitEntries)..where(
              (t) =>
                  t.id.equals(id) &
                  t.syncStatus.isIn([
                    SyncStatus.pending.storageName,
                    SyncStatus.failed.storageName,
                  ]),
            ))
            .write(
              VisitEntriesCompanion(
                syncStatus: Value(SyncStatus.syncing.storageName),
              ),
            );
    return updated > 0;
  }

  Future<void> markSynced(String id, DateTime syncedAt) {
    return (_db.update(_db.visitEntries)..where((t) => t.id.equals(id))).write(
      VisitEntriesCompanion(
        syncStatus: Value(SyncStatus.synced.storageName),
        syncedAt: Value(syncedAt),
        nextAttemptAt: const Value(null),
        lastFailure: const Value(null),
        attempts: const Value(0),
      ),
    );
  }

  Future<void> markFailed({
    required String id,
    required SyncFailureKind kind,
    required int attempts,
    required DateTime? nextAttemptAt,
  }) {
    return (_db.update(_db.visitEntries)..where((t) => t.id.equals(id))).write(
      VisitEntriesCompanion(
        syncStatus: Value(SyncStatus.failed.storageName),
        lastFailure: Value(kind.name),
        attempts: Value(attempts),
        nextAttemptAt: Value(nextAttemptAt),
      ),
    );
  }

  Future<DateTime?> earliestNextAttempt() async {
    final now = clock.now();
    final query = _db.selectOnly(_db.visitEntries)
      ..addColumns([_db.visitEntries.nextAttemptAt.min()])
      ..where(
        _db.visitEntries.syncStatus.equals(SyncStatus.failed.storageName) &
            _db.visitEntries.nextAttemptAt.isBiggerThanValue(now),
      );
    final row = await query.getSingleOrNull();
    return row?.read(_db.visitEntries.nextAttemptAt.min());
  }

  Future<void> forceRetryNow(String id) {
    final past = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return (_db.update(_db.visitEntries)..where((t) => t.id.equals(id))).write(
      VisitEntriesCompanion(
        nextAttemptAt: Value(past),
        syncStatus: Value(SyncStatus.failed.storageName),
      ),
    );
  }

  Future<void> deleteVisit(String id) {
    return (_db.delete(_db.visitEntries)..where((t) => t.id.equals(id))).go();
  }

  Future<Visit?> getById(String id) async {
    final row = await (_db.select(
      _db.visitEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : visitFromRow(row);
  }
}
