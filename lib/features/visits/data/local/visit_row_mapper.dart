import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:field_log/features/visits/data/local/visits_database.dart';
import 'package:field_log/features/visits/domain/entities/shop_name.dart';
import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/entities/visit_note.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';

Visit visitFromRow(VisitRow row) {
  return Visit(
    id: row.id,
    shopName: ShopName(row.shopName),
    outcome: visitOutcomeFromStorage(row.outcome),
    note: row.note == null || row.note!.isEmpty ? null : VisitNote(row.note!),
    createdAt: row.createdAt.toUtc(),
    updatedAt: (row.updatedAt).toUtc(),
    visitDate: (row.visitDate).toUtc(),
    photoPaths: _decodePhotos(row.photoPaths),
    syncStatus: syncStatusFromStorage(row.syncStatus),
    attempts: row.attempts,
    nextAttemptAt: row.nextAttemptAt?.toUtc(),
    lastFailure: row.lastFailure == null
        ? null
        : SyncFailureKind.values.byName(row.lastFailure!),
    syncedAt: row.syncedAt?.toUtc(),
  );
}

VisitEntriesCompanion visitToCompanion(Visit visit) {
  return VisitEntriesCompanion.insert(
    id: visit.id,
    shopName: visit.shopName.value,
    outcome: visit.outcome.storageName,
    note: Value(visit.note?.value),
    createdAt: visit.createdAt,
    updatedAt: visit.updatedAt,
    visitDate: visit.visitDate,
    photoPaths: Value(jsonEncode(visit.photoPaths)),
    syncStatus: visit.syncStatus.storageName,
    attempts: Value(visit.attempts),
    nextAttemptAt: Value(visit.nextAttemptAt),
    lastFailure: Value(visit.lastFailure?.name),
    syncedAt: Value(visit.syncedAt),
  );
}

List<String> _decodePhotos(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded.whereType<String>().toList();
    }
  } on Object {
    return const [];
  }
  return const [];
}
