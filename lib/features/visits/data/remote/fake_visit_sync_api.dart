import 'dart:convert';
import 'dart:math';

import 'package:field_log/features/visits/data/remote/dto/visit_ack_dto.dart';
import 'package:field_log/features/visits/data/remote/dto/visit_upload_dto.dart';
import 'package:field_log/features/visits/data/remote/stub_server_store.dart';
import 'package:field_log/features/visits/data/remote/visit_sync_api.dart';
import 'package:field_log/features/visits/data/sync/sync_failure.dart';
import 'package:field_log/features/visits/domain/entities/sync_endpoint_mode.dart';
import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_log/features/visits/domain/repositories/sync_endpoint_settings.dart';

class FakeVisitSyncApi implements VisitSyncApi {
  FakeVisitSyncApi({
    required StubServerStore store,
    required SyncEndpointSettings endpointSettings,
    Random? random,
    Duration simulatedLatency = const Duration(seconds: 2),
  }) : _store = store,
       _endpointSettings = endpointSettings,
       _random = random ?? Random(),
       _simulatedLatency = simulatedLatency;

  final StubServerStore _store;
  final SyncEndpointSettings _endpointSettings;
  final Random _random;

  Duration _simulatedLatency;

  static const _rawJsonAckTemplate = '''
{
  "id": "placeholder",
  "acceptedAt": "2026-01-01T00:00:00.000Z"
}
''';

  @override
  Duration get simulatedLatency => _simulatedLatency;

  @override
  set simulatedLatency(Duration value) => _simulatedLatency = value;

  @override
  Future<DateTime> upload(Visit visit) async {
    // =========================================================================
    // TODO(api-integration): Replace simulated delay and static JSON parsing
    // with live API endpoint: POST /v1/visits
    // =========================================================================
    await Future<void>.delayed(_simulatedLatency);

    final mode = await _endpointSettings.getMode();
    switch (mode) {
      case SyncEndpointMode.serverDown:
        throw SyncFailure(
          SyncFailureKind.server,
          'Simulated server unavailable',
        );
      case SyncEndpointMode.flaky:
        if (_random.nextBool()) {
          throw SyncFailure(SyncFailureKind.network, 'Simulated flaky failure');
        }
      case SyncEndpointMode.healthy:
        break;
    }

    final dto = VisitUploadDto(
      id: visit.id,
      shopName: visit.shopName.value,
      outcome: visit.outcome.storageName,
      note: visit.note?.value,
      createdAt: visit.createdAt.toIso8601String(),
    );
    final rawJsonResponse = jsonEncode(dto.toJson());
    jsonDecode(rawJsonResponse);

    final acceptedAt = await _store.accept(visit.id);

    final rawAck = _rawJsonAckTemplate
        .replaceFirst('placeholder', visit.id)
        .replaceFirst('2026-01-01T00:00:00.000Z', acceptedAt.toIso8601String());
    final ack = VisitAckDto.fromJson(
      jsonDecode(rawAck) as Map<String, dynamic>,
    );
    return DateTime.parse(ack.acceptedAt).toUtc();
  }
}
