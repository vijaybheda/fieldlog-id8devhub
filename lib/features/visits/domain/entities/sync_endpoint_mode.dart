enum SyncEndpointMode { healthy, flaky, serverDown }

extension SyncEndpointModeX on SyncEndpointMode {
  String get storageName => name;
}

SyncEndpointMode syncEndpointModeFromStorage(String value) {
  return SyncEndpointMode.values.firstWhere(
    (e) => e.name == value,
    orElse: () => SyncEndpointMode.healthy,
  );
}
