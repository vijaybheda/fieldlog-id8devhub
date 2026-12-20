enum SyncStatus { pending, syncing, synced, failed }

extension SyncStatusX on SyncStatus {
  String get storageName => name;
}

SyncStatus syncStatusFromStorage(String value) {
  return SyncStatus.values.firstWhere(
    (e) => e.name == value,
    orElse: () => SyncStatus.pending,
  );
}
