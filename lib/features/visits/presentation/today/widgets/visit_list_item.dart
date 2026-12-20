import 'dart:io';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_radius.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/app/theme/app_typography.dart';
import 'package:field_log/app/theme/sync_status_colors.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/core/utils/visit_formatters.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/presentation/sync/widgets/sync_status_indicator.dart';

class VisitListItem extends StatefulWidget {
  const VisitListItem({
    required this.visit,
    required this.onTap,
    this.onRetry,
    this.onPhotoTap,
    super.key,
  });

  final Visit visit;
  final VoidCallback onTap;
  final VoidCallback? onRetry;
  final VoidCallback? onPhotoTap;

  @override
  State<VisitListItem> createState() => _VisitListItemState();
}

class _VisitListItemState extends State<VisitListItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant VisitListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _syncPulse() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final syncing = widget.visit.syncStatus == SyncStatus.syncing;
    if (syncing && !reduceMotion) {
      if (!_pulse.isAnimating) {
        _pulse.repeat(reverse: true);
      }
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final visit = widget.visit;
    final notePreview = visit.note?.value;
    final statusColors = Theme.of(context).extension<SyncStatusColors>()!;
    final accent = visit.syncStatus == SyncStatus.synced
        ? AppColors.muted
        : statusColors.forStatus(visit.syncStatus);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final retrySeconds = visit.nextAttemptAt
        ?.difference(clock.now())
        .inSeconds
        .clamp(0, 9999);
    final idleBorder = isDark ? AppColors.dividerDark : AppColors.divider;
    final pulseColor = statusColors.forStatus(SyncStatus.syncing);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final syncing = visit.syncStatus == SyncStatus.syncing && !reduceMotion;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 12),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) {
            final t = syncing ? _pulse.value : 0.0;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surface,
                borderRadius: AppRadius.lg,
                border: Border.all(
                  color: Color.lerp(idleBorder, pulseColor, t * 0.7)!,
                  width: 1 + (t * 0.6),
                ),
              ),
              child: child,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 72,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            VisitFormatters.clock12(visit.createdAt),
                            style: AppTypography.clock(context),
                          ),
                          Text(
                            VisitFormatters.period(visit.createdAt),
                            style: AppTypography.caption(context)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  visit.shopName.value,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.rowTitle(context),
                                ),
                              ),
                              SyncStatusIndicator(
                                status: visit.syncStatus,
                                compact: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.1),
                                  borderRadius: AppRadius.pill,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    VisitFormatters.outcomeLabel(visit.outcome),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ),
                              if (visit.photoPaths.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '${visit.photoPaths.length} photo${visit.photoPaths.length == 1 ? '' : 's'}',
                                  style: AppTypography.caption(context),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (visit.photoPaths.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: GestureDetector(
                          onTap: widget.onPhotoTap ?? widget.onTap,
                          child: ClipRRect(
                            borderRadius: AppRadius.sm,
                            child: Image.file(
                              File(visit.photoPaths.first),
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox(width: 56, height: 56),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (notePreview != null && notePreview.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.paperDark
                          : const Color(0xFFF6F4EF),
                      borderRadius: AppRadius.sm,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Text(
                        notePreview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(context),
                      ),
                    ),
                  ),
                ],
                if (visit.syncStatus == SyncStatus.failed) ...[
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.failed.withValues(alpha: 0.08),
                      borderRadius: AppRadius.sm,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              visit.lastFailure == null
                                  ? AppStrings.statusFailed
                                  : VisitFormatters.failureLabel(
                                      visit.lastFailure!,
                                    ),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.failed,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          if (retrySeconds != null && retrySeconds > 0)
                            Text(
                              'Retry in ${retrySeconds}s',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppColors.failed,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.onRetry != null) ...[
                    const SizedBox(height: 8),
                    AdaptiveButton(
                      onPressed: widget.onRetry,
                      label: AppStrings.retryUpload,
                      style: AdaptiveButtonStyle.plain,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
