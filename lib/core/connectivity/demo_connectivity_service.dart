import 'dart:async';

import 'package:field_log/core/connectivity/connectivity_service.dart';

enum DemoNetworkMode { auto, online, offline, flaky }

class DemoConnectivityService implements ConnectivityService {
  DemoConnectivityService(this._inner);

  final PlatformConnectivityService _inner;
  final _controller = StreamController<bool>.broadcast();
  DemoNetworkMode _mode = DemoNetworkMode.auto;
  StreamSubscription<bool>? _sub;

  DemoNetworkMode get mode => _mode;

  void startListening() {
    _inner.startListening();
    _sub ??= _inner.onConnectionChanged.listen((_) {
      unawaited(_emit());
    });
  }

  Future<void> setMode(DemoNetworkMode mode) async {
    _mode = mode;
    await _emit();
  }

  Future<void> _emit() async {
    _controller.add(await hasConnection);
  }

  @override
  Stream<bool> get onConnectionChanged => _controller.stream;

  @override
  Future<bool> get hasConnection async {
    return switch (_mode) {
      DemoNetworkMode.offline => false,
      DemoNetworkMode.online || DemoNetworkMode.flaky => true,
      DemoNetworkMode.auto => _inner.hasConnection,
    };
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    await _controller.close();
    await _inner.dispose();
  }
}
