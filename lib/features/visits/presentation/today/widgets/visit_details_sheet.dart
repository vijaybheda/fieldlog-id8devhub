import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/app/theme/app_typography.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/core/utils/visit_formatters.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/presentation/sync/widgets/sync_status_indicator.dart';
import 'package:field_log/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:field_log/shared/widgets/app_bottom_sheet.dart';
import 'package:field_log/shared/widgets/confirm_dialog.dart';
import 'package:intl/intl.dart';

Future<void> showVisitDetailsSheet({
  required BuildContext context,
  required Visit visit,
  VoidCallback? onRetry,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  return showAppBottomSheet<void>(
    context: context,
    builder: (context) {
      return BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
        builder: (context, state) {
          var live = visit;
          if (state is TodayLoaded) {
            for (final item in state.visits) {
              if (item.id == visit.id) {
                live = item;
                break;
              }
            }
          }
          return _VisitDetailsBody(
            visit: live,
            onRetry: onRetry,
            onEdit: onEdit,
            onDelete: onDelete,
          );
        },
      );
    },
  );
}

class _VisitDetailsBody extends StatelessWidget {
  const _VisitDetailsBody({
    required this.visit,
    this.onRetry,
    this.onEdit,
    this.onDelete,
  });

  final Visit visit;
  final VoidCallback? onRetry;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSheetGrabber(),
          Text(
            AppStrings.visitDetailsTitle,
            style: AppTypography.title(context),
          ),
          AppSpacing.sectionGap,
          Text(visit.shopName.value, style: AppTypography.rowTitle(context)),
          AppSpacing.fieldGap,
          Text(
            [
              VisitFormatters.timeLocal(visit.createdAt),
              VisitFormatters.outcomeLabel(visit.outcome),
            ].join(' · '),
            style: AppTypography.body(context),
          ),
          if (visit.note case final note? when note.value.isNotEmpty) ...[
            AppSpacing.fieldGap,
            Text(note.value, style: AppTypography.body(context)),
          ],
          AppSpacing.sectionGap,
          Row(
            children: [
              SyncStatusIndicator(
                key: ValueKey(visit.id),
                status: visit.syncStatus,
              ),
              AppSpacing.iconTextGap,
              Text(switch (visit.syncStatus) {
                SyncStatus.synced => AppStrings.statusSynced,
                SyncStatus.pending => AppStrings.statusPending,
                SyncStatus.syncing => AppStrings.statusSyncing,
                SyncStatus.failed => AppStrings.statusFailed,
              }, style: AppTypography.body(context)),
            ],
          ),
          if (visit.lastFailure case final failure?) ...[
            AppSpacing.fieldGap,
            Text(
              VisitFormatters.failureLabel(failure),
              style: AppTypography.caption(context),
            ),
          ],
          if (visit.nextAttemptAt case final next?) ...[
            AppSpacing.fieldGap,
            Text(
              '${AppStrings.nextRetryLabel}: ${DateFormat.jm().format(next.toLocal())}',
              style: AppTypography.caption(context),
            ),
          ],
          AppSpacing.sectionGap,
          Row(
            children: [
              if (onEdit != null)
                Expanded(
                  child: AdaptiveButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onEdit!();
                    },
                    label: AppStrings.editVisitTitle,
                    style: AdaptiveButtonStyle.bordered,
                  ),
                ),
              if (onEdit != null && onDelete != null) const SizedBox(width: 8),
              if (onDelete != null)
                Expanded(
                  child: AdaptiveButton(
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context: context,
                        title: AppStrings.deleteTitle,
                        message: AppStrings.deleteMessage,
                        confirmLabel: AppStrings.deleteConfirm,
                      );
                      if (ok && context.mounted) {
                        Navigator.of(context).pop();
                        onDelete!();
                      }
                    },
                    label: AppStrings.deleteConfirm,
                    style: AdaptiveButtonStyle.bordered,
                  ),
                ),
            ],
          ),
          if (onRetry != null &&
              (visit.syncStatus == SyncStatus.failed ||
                  visit.syncStatus == SyncStatus.pending)) ...[
            AppSpacing.fieldGap,
            AdaptiveButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry!();
              },
              label: AppStrings.retryNow,
            ),
          ],
        ],
      ),
    );
  }
}
