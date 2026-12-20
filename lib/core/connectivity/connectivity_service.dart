import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConnectivityService {
  Stream<bool> get onConnectionChanged;

  Future<bool> get hasConnection;
}

class PlatformConnectivityService implements ConnectivityService {
  PlatformConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final _controller = StreamController<bool>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool? _lastOnline;

  void startListening() {
    _subscription ??= _connectivity.onConnectivityChanged.listen((results) {
      unawaited(_emitFromResults(results));
    });
    unawaited(_connectivity.checkConnectivity().then(_emitFromResults));
  }

  Future<void> _emitFromResults(List<ConnectivityResult> results) async {
    final online = await _resolveOnline(results);
    if (_lastOnline == online) {
      return;
    }
    _lastOnline = online;
    _controller.add(online);
  }

  Future<bool> _resolveOnline(List<ConnectivityResult> results) async {
    if (results.isEmpty) {
      return false;
    }
    return results.any((result) {
      switch (result) {
        case ConnectivityResult.mobile:
        case ConnectivityResult.wifi:
        case ConnectivityResult.ethernet:
        case ConnectivityResult.vpn:
        case ConnectivityResult.other:
          return true;
        case ConnectivityResult.none:
        case ConnectivityResult.bluetooth:
          return false;
        default:
          return false;
      }
    });
  }

  @override
  Stream<bool> get onConnectionChanged => _controller.stream;

  @override
  Future<bool> get hasConnection async {
    final results = await _connectivity.checkConnectivity();
    return _resolveOnline(results);
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }
}
