import 'dart:async';
import 'dart:io';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/navigation/navigation_extensions.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/core/platform/platform_ui.dart';
import 'package:field_log/features/visits/domain/entities/visit.dart';
import 'package:field_log/features/visits/presentation/log_visit/log_visit_page.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_status_cubit.dart';
import 'package:field_log/features/visits/presentation/sync/bloc/sync_status_state.dart';
import 'package:field_log/features/visits/presentation/sync/widgets/sync_status_sheet.dart';
import 'package:field_log/features/visits/presentation/today/bloc/today_visits_bloc.dart';
import 'package:field_log/features/visits/presentation/today/widgets/demo_network_sheet.dart';
import 'package:field_log/features/visits/presentation/today/widgets/photo_viewer_page.dart';
import 'package:field_log/features/visits/presentation/today/widgets/today_date_bar.dart';
import 'package:field_log/features/visits/presentation/today/widgets/today_filters.dart';
import 'package:field_log/features/visits/presentation/today/widgets/visit_details_sheet.dart';
import 'package:field_log/features/visits/presentation/today/widgets/visit_list_item.dart';
import 'package:field_log/shared/widgets/app_icon.dart';
import 'package:field_log/shared/widgets/skeleton_box.dart';
import 'package:field_log/shared/widgets/state_message_view.dart';

class TodayVisitsPage extends StatelessWidget {
  const TodayVisitsPage({required this.liveBackend, super.key});

  final bool liveBackend;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncStatusCubit, SyncBannerState>(
      builder: (context, bannerState) {
        return AdaptiveScaffold(
          appBar: AdaptiveAppBar(
            title: AppStrings.appName,
            titleWidget: liveBackend
                ? null
                : DemoAppTitle(
                    onLongPress: () => showDemoNetworkSheet(context),
                  ),
            useNativeToolbar: true,
            actions: syncAttentionActions(context: context, state: bannerState),
          ),
          body: const SafeArea(child: _TodayBody()),
          floatingActionButton: AdaptiveFloatingActionButton(
            onPressed: () => _openLogVisit(context),
            backgroundColor: AppColors.cta,
            foregroundColor: AppColors.onCta,
            tooltip: AppStrings.logVisitFab,
            child: const AppIcon(
              icon: AppIcons.add,
              size: 22,
              color: AppColors.onCta,
            ),
          ),
        );
      },
    );
  }

  Future<void> _openLogVisit(BuildContext context) async {
    final saved = await context.pushScreen<bool>(const LogVisitPage());
    if (saved == true && context.mounted) {
      AdaptiveSnackBar.show(
        context,
        message: AppStrings.savedOnDevice,
        type: AdaptiveSnackBarType.success,
      );
    }
  }
}

class _TodayBody extends StatelessWidget {
  const _TodayBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
      builder: (context, state) {
        return switch (state) {
          TodayLoading() => const _TodaySkeleton(),
          TodayFailure() => StateMessageView(
            title: AppStrings.listLoadError,
            message: AppStrings.retry,
            icon: AppIcons.alert,
            actionLabel: AppStrings.retry,
            onAction: () =>
                context.read<TodayVisitsBloc>().add(const TodayStarted()),
          ),
          TodayLoaded() => _TodayLoadedBody(state: state),
        };
      },
    );
  }
}

class _TodayLoadedBody extends StatefulWidget {
  const _TodayLoadedBody({required this.state});

  final TodayLoaded state;

  @override
  State<_TodayLoadedBody> createState() => _TodayLoadedBodyState();
}

class _TodayLoadedBodyState extends State<_TodayLoadedBody> {
  var _slideFromRight = true;

  TodayLoaded get state => widget.state;

  @override
  void didUpdateWidget(covariant _TodayLoadedBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.day != widget.state.day) {
      _slideFromRight = widget.state.day.isAfter(oldWidget.state.day);
    }
  }

  Future<void> _refresh(BuildContext context) async {
    context.read<TodayVisitsBloc>().add(const TodaySyncRequested(force: true));
  }

  @override
  Widget build(BuildContext context) {
    final visible = state.visibleVisits;
    final listBody = _dayList(visible);
    final children = <Widget>[
      TodayDateBar(
        day: state.day,
        onPrevious: () => context.read<TodayVisitsBloc>().add(
          TodayDaySelected(state.day.subtract(const Duration(days: 1))),
        ),
        onNext: () => context.read<TodayVisitsBloc>().add(
          TodayDaySelected(state.day.add(const Duration(days: 1))),
        ),
      ),
      TodayFilters(
        query: state.query,
        outcomeFilter: state.outcomeFilter,
        onQuery: (value) =>
            context.read<TodayVisitsBloc>().add(TodaySearchChanged(value)),
        onOutcome: (value) => context.read<TodayVisitsBloc>().add(
          TodayOutcomeFilterChanged(value),
        ),
      ),
      const SizedBox(height: 12),
      AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(state.day);
          final begin = _slideFromRight
              ? (incoming ? const Offset(0.08, 0) : const Offset(-0.08, 0))
              : (incoming ? const Offset(-0.08, 0) : const Offset(0.08, 0));
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: begin,
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(key: ValueKey(state.day), child: listBody),
      ),
    ];

    if (Platform.isIOS) {
      return CustomScrollView(
        physics: PlatformUi.listScrollPhysics(context),
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: () => _refresh(context)),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: AppSpacing.fabClearance),
            sliver: SliverList.list(children: children),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        physics: PlatformUi.listScrollPhysics(context),
        padding: const EdgeInsets.only(bottom: AppSpacing.fabClearance),
        children: children,
      ),
    );
  }

  Widget _dayList(List<Visit> visible) {
    return Column(
      children: [
        if (visible.isEmpty)
          const StateMessageView(
            title: AppStrings.emptyTodayTitle,
            message: AppStrings.emptyTodayBody,
            icon: AppIcons.add,
          )
        else
          for (final visit in visible)
            VisitListItem(
              key: ValueKey(visit.id),
              visit: visit,
              onRetry: () => context.read<TodayVisitsBloc>().add(
                TodayVisitRetryRequested(visit.id),
              ),
              onPhotoTap: visit.photoPaths.isEmpty
                  ? null
                  : () => context.pushScreen<void>(
                      PhotoViewerPage(
                        title: visit.shopName.value,
                        paths: visit.photoPaths,
                      ),
                    ),
              onTap: () => _openDetails(context, visit),
            ),
        if (state.earlierUnsyncedCount > 0)
          Padding(
            padding: AppSpacing.screenPadding,
            child: Text(
              '${state.earlierUnsyncedCount} ${AppStrings.earlierUnsynced}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.pending,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  void _openDetails(BuildContext context, Visit visit) {
    unawaited(
      showVisitDetailsSheet(
        context: context,
        visit: visit,
        onRetry: () => context.read<TodayVisitsBloc>().add(
          TodayVisitRetryRequested(visit.id),
        ),
        onEdit: () async {
          final saved = await context.pushScreen<bool>(
            LogVisitPage(existing: visit),
          );
          if (saved == true && context.mounted) {
            AdaptiveSnackBar.show(
              context,
              message: AppStrings.savedOnDevice,
              type: AdaptiveSnackBarType.success,
            );
          }
        },
        onDelete: () =>
            context.read<TodayVisitsBloc>().add(TodayVisitDeleted(visit.id)),
      ),
    );
  }
}

class _TodaySkeleton extends StatelessWidget {
  const _TodaySkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.screenPadding,
      children: const [
        SkeletonBox(height: 28, width: 180),
        AppSpacing.fieldGap,
        SkeletonBox(height: 72, width: double.infinity),
        AppSpacing.sectionGap,
        SkeletonBox(height: 120, width: double.infinity),
        AppSpacing.fieldGap,
        SkeletonBox(height: 120, width: double.infinity),
      ],
    );
  }
}
