import 'package:field_log/features/visits/domain/entities/visit.dart';

abstract class VisitSyncApi {
  Future<DateTime> upload(Visit visit);

  Duration get simulatedLatency;
  set simulatedLatency(Duration value);
}
