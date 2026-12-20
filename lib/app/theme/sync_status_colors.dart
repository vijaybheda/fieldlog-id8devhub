import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';

@immutable
class SyncStatusColors extends ThemeExtension<SyncStatusColors> {
  const SyncStatusColors({
    required this.synced,
    required this.pending,
    required this.syncing,
    required this.failed,
  });

  final Color synced;
  final Color pending;
  final Color syncing;
  final Color failed;

  Color forStatus(SyncStatus status) {
    return switch (status) {
      SyncStatus.synced => synced,
      SyncStatus.pending => pending,
      SyncStatus.syncing => syncing,
      SyncStatus.failed => failed,
    };
  }

  @override
  SyncStatusColors copyWith({
    Color? synced,
    Color? pending,
    Color? syncing,
    Color? failed,
  }) {
    return SyncStatusColors(
      synced: synced ?? this.synced,
      pending: pending ?? this.pending,
      syncing: syncing ?? this.syncing,
      failed: failed ?? this.failed,
    );
  }

  @override
  SyncStatusColors lerp(ThemeExtension<SyncStatusColors>? other, double t) {
    if (other is! SyncStatusColors) {
      return this;
    }
    return SyncStatusColors(
      synced: Color.lerp(synced, other.synced, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      syncing: Color.lerp(syncing, other.syncing, t)!,
      failed: Color.lerp(failed, other.failed, t)!,
    );
  }

  static const light = SyncStatusColors(
    synced: AppColors.synced,
    pending: AppColors.pending,
    syncing: AppColors.syncing,
    failed: AppColors.failed,
  );

  static const dark = SyncStatusColors(
    synced: Color(0xFF6CC08F),
    pending: Color(0xFFE0A43A),
    syncing: Color(0xFF7FA8E8),
    failed: Color(0xFFF08A82),
  );
}
