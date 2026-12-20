import 'dart:io';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/app/theme/app_typography.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_status_cubit.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_status_state.dart';
import 'package:field_log/shared/widgets/app_bottom_sheet.dart';
import 'package:field_log/shared/widgets/app_icon.dart';

bool syncNeedsAttention(SyncBannerState state) {
  return switch (state) {
    SyncBannerHidden() || SyncBannerAllSynced() => false,
    SyncBannerOffline() ||
    SyncBannerSyncing() ||
    SyncBannerRetryScheduled() => true,
  };
}

String? syncAttentionMessage(SyncBannerState state) {
  return switch (state) {
    SyncBannerHidden() || SyncBannerAllSynced() => null,
    SyncBannerOffline(:final unsyncedCount) =>
      '${AppStrings.offlineBanner} ($unsyncedCount)',
    SyncBannerSyncing(:final done, :final total) =>
      '${AppStrings.syncingProgress} $done/$total',
    SyncBannerRetryScheduled(:final failedCount, :final secondsRemaining) =>
      '${AppStrings.failedRetryIn} ${secondsRemaining}s ($failedCount)',
  };
}

List<AdaptiveAppBarAction>? syncAttentionActions({
  required BuildContext context,
  required SyncBannerState state,
}) {
  if (!syncNeedsAttention(state)) {
    return null;
  }
  final message = syncAttentionMessage(state)!;
  return [
    AdaptiveAppBarAction(
      iosSymbol: switch (state) {
        SyncBannerOffline() => 'wifi.slash',
        SyncBannerSyncing() => 'arrow.triangle.2.circlepath',
        SyncBannerRetryScheduled() => 'exclamationmark.circle',
        SyncBannerHidden() ||
        SyncBannerAllSynced() => 'arrow.triangle.2.circlepath',
      },
      icon: switch (state) {
        SyncBannerOffline() =>
          Platform.isIOS ? CupertinoIcons.wifi_slash : Icons.cloud_off,
        SyncBannerSyncing() =>
          Platform.isIOS ? CupertinoIcons.arrow_2_circlepath : Icons.sync,
        SyncBannerRetryScheduled() =>
          Platform.isIOS
              ? CupertinoIcons.exclamationmark_circle
              : Icons.error_outline,
        SyncBannerHidden() || SyncBannerAllSynced() =>
          Platform.isIOS ? CupertinoIcons.arrow_2_circlepath : Icons.sync,
      },
      label: message,
      onPressed: () => showSyncStatusSheet(context),
    ),
  ];
}

Future<void> showSyncStatusSheet(BuildContext context) {
  return showAppBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      return BlocProvider.value(
        value: context.read<SyncStatusCubit>(),
        child: const SyncStatusSheet(),
      );
    },
  );
}

class SyncStatusSheet extends StatelessWidget {
  const SyncStatusSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncStatusCubit, SyncBannerState>(
      builder: (context, state) {
        final message = syncAttentionMessage(state) ?? AppStrings.allSynced;
        final (color, icon) = switch (state) {
          SyncBannerOffline() => (AppColors.offline, AppIcons.cloudOff),
          SyncBannerSyncing() => (AppColors.syncing, AppIcons.sync),
          SyncBannerRetryScheduled() => (AppColors.failed, AppIcons.alert),
          SyncBannerHidden() ||
          SyncBannerAllSynced() => (AppColors.synced, AppIcons.check),
        };
        final showRetry = state is SyncBannerRetryScheduled;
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
                AppStrings.syncStatusTitle,
                style: AppTypography.title(context),
              ),
              AppSpacing.sectionGap,
              Row(
                children: [
                  AppIcon(icon: icon, size: 20, color: color),
                  AppSpacing.iconTextGap,
                  Expanded(
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: color, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (showRetry) ...[
                AppSpacing.sectionGap,
                AdaptiveButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.read<SyncStatusCubit>().retryNow();
                  },
                  label: AppStrings.retryNow,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
