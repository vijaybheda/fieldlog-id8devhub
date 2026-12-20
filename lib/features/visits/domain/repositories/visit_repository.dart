import 'package:field_log/features/visits/domain/entities/shop_name.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/entities/visit_note.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';

abstract class VisitRepository {
  Stream<List<Visit>> watchVisitsForDay(DateTime localDay);

  Stream<int> watchEarlierUnsyncedCount(DateTime localDay);

  Stream<({int pending, int failed})> watchSyncCounts();

  Future<Visit?> getVisit(String id);

  Future<void> addVisit({
    required ShopName shopName,
    required VisitOutcome outcome,
    required DateTime visitDate,
    VisitNote? note,
    List<String> photoPaths = const [],
  });

  Future<void> updateVisit(Visit visit);

  Future<void> deleteVisit(String visitId);

  Future<void> requestSync({bool force = false});

  Future<void> retryVisit(String visitId);
}
