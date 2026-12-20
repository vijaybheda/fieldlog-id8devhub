import 'package:equatable/equatable.dart';

sealed class SyncBannerState extends Equatable {
  const SyncBannerState();

  @override
  List<Object?> get props => [];
}

final class SyncBannerHidden extends SyncBannerState {
  const SyncBannerHidden();
}

final class SyncBannerOffline extends SyncBannerState {
  const SyncBannerOffline({required this.unsyncedCount});

  final int unsyncedCount;

  @override
  List<Object?> get props => [unsyncedCount];
}

final class SyncBannerSyncing extends SyncBannerState {
  const SyncBannerSyncing({required this.done, required this.total});

  final int done;
  final int total;

  @override
  List<Object?> get props => [done, total];
}

final class SyncBannerAllSynced extends SyncBannerState {
  const SyncBannerAllSynced();
}

final class SyncBannerRetryScheduled extends SyncBannerState {
  const SyncBannerRetryScheduled({
    required this.failedCount,
    required this.secondsRemaining,
  });

  final int failedCount;
  final int secondsRemaining;

  @override
  List<Object?> get props => [failedCount, secondsRemaining];
}
