import 'dart:async';
import 'dart:io';

import 'package:field_log/features/visits/data/remote/visit_sync_api.dart';
import 'package:field_log/features/visits/data/sync/sync_failure.dart';
import 'package:field_log/features/visits/domain/entities/sync_failure_kind.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseVisitSyncApi implements VisitSyncApi {
  SupabaseVisitSyncApi({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Duration get simulatedLatency => Duration.zero;

  @override
  set simulatedLatency(Duration value) {}

  @override
  Future<DateTime> upload(Visit visit) async {
    try {
      await _ensureAnonymousSession();
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw SyncFailure(SyncFailureKind.rejected, 'No Supabase session');
      }

      await _client
          .from('visits')
          .upsert(
            {
              'id': visit.id,
              'user_id': userId,
              'shop_name': visit.shopName.value,
              'outcome': visit.outcome.storageName,
              'note': visit.note?.value,
              'created_at': visit.createdAt.toUtc().toIso8601String(),
            },
            onConflict: 'id',
            ignoreDuplicates: true,
          );

      final row = await _client
          .from('visits')
          .select('accepted_at')
          .eq('id', visit.id)
          .maybeSingle();

      final acceptedAt = row?['accepted_at'] as String?;
      if (acceptedAt == null) {
        throw SyncFailure(
          SyncFailureKind.server,
          'Visit ack missing after upsert',
        );
      }
      return DateTime.parse(acceptedAt).toUtc();
    } on SyncFailure {
      rethrow;
    } on TimeoutException {
      throw SyncFailure(SyncFailureKind.timeout, 'Supabase upload timed out');
    } on SocketException catch (e) {
      throw SyncFailure(SyncFailureKind.network, e.message);
    } on PostgrestException catch (e) {
      throw SyncFailure(_kindForPostgrest(e), e.message);
    } on AuthException catch (e) {
      throw SyncFailure(SyncFailureKind.rejected, e.message);
    } on Object catch (e) {
      throw SyncFailure(SyncFailureKind.server, e.toString());
    }
  }

  Future<void> _ensureAnonymousSession() async {
    if (_client.auth.currentSession != null) {
      return;
    }
    await _client.auth.signInAnonymously();
  }

  SyncFailureKind _kindForPostgrest(PostgrestException e) {
    final code = e.code ?? '';
    if (code == '42501' ||
        code == 'PGRST301' ||
        code == '401' ||
        code == '403') {
      return SyncFailureKind.rejected;
    }
    if (code.startsWith('5') || code == 'PGRST000') {
      return SyncFailureKind.server;
    }
    return SyncFailureKind.server;
  }
}
