import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/app/theme/app_typography.dart';
import 'package:field_log/core/connectivity/demo_connectivity_service.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/demo_network_cubit.dart';
import 'package:field_log/shared/widgets/app_bottom_sheet.dart';
import 'package:field_log/shared/widgets/app_icon.dart';

class DemoAppTitle extends StatelessWidget {
  const DemoAppTitle({required this.onLongPress, super.key});

  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final title = Text(
      AppStrings.appName,
      style:
          Theme.of(context).appBarTheme.titleTextStyle ??
          Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
    );
    return Semantics(
      button: true,
      label: AppStrings.appName,
      hint: AppStrings.demoNetworkHint,
      onLongPress: onLongPress,
      child: GestureDetector(
        onLongPress: onLongPress,
        behavior: HitTestBehavior.opaque,
        child: PlatformInfo.isIOS
            ? title
            : Align(alignment: Alignment.centerLeft, child: title),
      ),
    );
  }
}

Future<void> showDemoNetworkSheet(BuildContext context) {
  return showAppBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      return BlocProvider.value(
        value: context.read<DemoNetworkCubit>(),
        child: const DemoNetworkSheet(),
      );
    },
  );
}

class DemoNetworkSheet extends StatelessWidget {
  const DemoNetworkSheet({super.key});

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
            AppStrings.demoNetworkTitle,
            style: AppTypography.title(context),
          ),
          AppSpacing.fieldGap,
          Text(
            AppStrings.demoNetworkSubtitle,
            style: AppTypography.body(context),
          ),
          AppSpacing.sectionGap,
          BlocBuilder<DemoNetworkCubit, DemoNetworkMode>(
            builder: (context, mode) {
              return Column(
                children: [
                  for (final item in DemoNetworkMode.values)
                    _DemoModeRow(
                      label: switch (item) {
                        DemoNetworkMode.auto => AppStrings.networkAuto,
                        DemoNetworkMode.online => AppStrings.networkOnline,
                        DemoNetworkMode.offline => AppStrings.networkOffline,
                        DemoNetworkMode.flaky => AppStrings.networkFlaky,
                      },
                      selected: mode == item,
                      onTap: () async {
                        await context.read<DemoNetworkCubit>().select(item);
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DemoModeRow extends StatelessWidget {
  const _DemoModeRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.rowTitle(context).copyWith(
                  fontSize: 16,
                  color: selected ? AppColors.cta : null,
                ),
              ),
            ),
            if (selected)
              const AppIcon(
                icon: AppIcons.check,
                size: 20,
                color: AppColors.cta,
              ),
          ],
        ),
      ),
    );
  }
}
