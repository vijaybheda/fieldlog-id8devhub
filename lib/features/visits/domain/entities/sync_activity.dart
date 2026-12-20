import 'package:equatable/equatable.dart';

sealed class SyncActivity extends Equatable {
  const SyncActivity();

  @override
  List<Object?> get props => [];
}

final class SyncActivityIdle extends SyncActivity {
  const SyncActivityIdle();
}

final class SyncActivityRunning extends SyncActivity {
  const SyncActivityRunning({required this.done, required this.total});

  final int done;
  final int total;

  @override
  List<Object?> get props => [done, total];
}
