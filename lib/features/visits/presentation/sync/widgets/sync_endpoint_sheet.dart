import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/app/theme/app_typography.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/features/visits/domain/entities/sync_endpoint_mode.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_endpoint_cubit.dart';

Future<void> showSyncEndpointSheet(BuildContext context) {
  return AdaptiveBottomSheet.show<void>(
    context: context,
    detents: const [AdaptiveSheetDetent.medium, AdaptiveSheetDetent.large],
    initialDetent: AdaptiveSheetDetent.medium,
    builder: (context) => BlocProvider.value(
      value: context.read<SyncEndpointCubit>(),
      child: const _SyncEndpointSheetBody(),
    ),
  );
}

class _SyncEndpointSheetBody extends StatelessWidget {
  const _SyncEndpointSheetBody();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.syncEndpointTitle,
            style: AppTypography.title(context),
          ),
          AppSpacing.fieldGap,
          Text(
            AppStrings.syncEndpointSubtitle,
            style: AppTypography.caption(context),
          ),
          AppSpacing.sectionGap,
          BlocBuilder<SyncEndpointCubit, SyncEndpointMode>(
            builder: (context, mode) {
              return Column(
                children: [
                  _ModeTile(
                    label: AppStrings.endpointHealthy,
                    mode: SyncEndpointMode.healthy,
                    groupValue: mode,
                  ),
                  _ModeTile(
                    label: AppStrings.endpointFlaky,
                    mode: SyncEndpointMode.flaky,
                    groupValue: mode,
                  ),
                  _ModeTile(
                    label: AppStrings.endpointServerDown,
                    mode: SyncEndpointMode.serverDown,
                    groupValue: mode,
                  ),
                ],
              );
            },
          ),
          SizedBox(
            height: AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.label,
    required this.mode,
    required this.groupValue,
  });

  final String label;
  final SyncEndpointMode mode;
  final SyncEndpointMode groupValue;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<SyncEndpointMode>(
      title: Text(label),
      value: mode,
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) {
          context.read<SyncEndpointCubit>().select(value);
          Navigator.of(context).pop();
        }
      },
    );
  }
}
