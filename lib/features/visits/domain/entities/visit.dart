import 'package:equatable/equatable.dart';
import 'package:field_log/features/visits/domain/entities/shop_name.dart';
import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';
import 'package:field_log/features/visits/domain/entities/visit_note.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';

class Visit extends Equatable {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.createdAt,
    required this.updatedAt,
    required this.visitDate,
    required this.syncStatus,
    required this.attempts,
    this.note,
    this.photoPaths = const [],
    this.nextAttemptAt,
    this.lastFailure,
    this.syncedAt,
  });

  final String id;
  final ShopName shopName;
  final VisitOutcome outcome;
  final VisitNote? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime visitDate;
  final List<String> photoPaths;
  final SyncStatus syncStatus;
  final int attempts;
  final DateTime? nextAttemptAt;
  final SyncFailureKind? lastFailure;
  final DateTime? syncedAt;

  Visit copyWith({
    ShopName? shopName,
    VisitOutcome? outcome,
    VisitNote? note,
    DateTime? updatedAt,
    DateTime? visitDate,
    List<String>? photoPaths,
    SyncStatus? syncStatus,
    int? attempts,
    DateTime? nextAttemptAt,
    SyncFailureKind? lastFailure,
    DateTime? syncedAt,
    bool clearNote = false,
    bool clearNextAttemptAt = false,
    bool clearLastFailure = false,
    bool clearSyncedAt = false,
  }) {
    return Visit(
      id: id,
      shopName: shopName ?? this.shopName,
      outcome: outcome ?? this.outcome,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      visitDate: visitDate ?? this.visitDate,
      photoPaths: photoPaths ?? this.photoPaths,
      syncStatus: syncStatus ?? this.syncStatus,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: clearNextAttemptAt
          ? null
          : (nextAttemptAt ?? this.nextAttemptAt),
      lastFailure: clearLastFailure ? null : (lastFailure ?? this.lastFailure),
      syncedAt: clearSyncedAt ? null : (syncedAt ?? this.syncedAt),
    );
  }

  bool get needsSync =>
      syncStatus == SyncStatus.pending || syncStatus == SyncStatus.failed;

  @override
  List<Object?> get props => [
    id,
    shopName,
    outcome,
    note,
    createdAt,
    updatedAt,
    visitDate,
    photoPaths,
    syncStatus,
    attempts,
    nextAttemptAt,
    lastFailure,
    syncedAt,
  ];
}
