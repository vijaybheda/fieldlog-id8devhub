import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/sync_status_colors.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/features/visits/domain/entities/sync_status.dart';
import 'package:field_log/shared/widgets/app_icon.dart';

class SyncStatusIndicator extends StatefulWidget {
  const SyncStatusIndicator({
    required this.status,
    this.compact = false,
    super.key,
  });

  final SyncStatus status;
  final bool compact;

  @override
  State<SyncStatusIndicator> createState() => _SyncStatusIndicatorState();
}

class _SyncStatusIndicatorState extends State<SyncStatusIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _uploaded = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );
  late final Animation<double> _uploadedScale = Tween<double>(
    begin: 0.55,
    end: 1,
  ).animate(CurvedAnimation(parent: _uploaded, curve: Curves.easeOutBack));
  late final Animation<double> _uploadedFade = Tween<double>(
    begin: 0.35,
    end: 1,
  ).animate(CurvedAnimation(parent: _uploaded, curve: Curves.easeOut));
  late SyncStatus _previous = widget.status;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSpin();
  }

  @override
  void didUpdateWidget(covariant SyncStatusIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    final becameSynced =
        widget.status == SyncStatus.synced &&
        (_previous == SyncStatus.syncing || _previous == SyncStatus.pending);
    _previous = widget.status;
    _syncSpin();
    if (becameSynced && !MediaQuery.disableAnimationsOf(context)) {
      _uploaded.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _uploaded.dispose();
    super.dispose();
  }

  void _syncSpin() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (widget.status == SyncStatus.syncing && !reduceMotion) {
      if (!_spin.isAnimating) {
        _spin.repeat();
      }
    } else {
      _spin
        ..stop()
        ..value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SyncStatusColors>()!;
    final color = switch (widget.status) {
      SyncStatus.synced =>
        colors.forStatus(widget.status).withValues(alpha: 0.55),
      SyncStatus.pending ||
      SyncStatus.syncing ||
      SyncStatus.failed => colors.forStatus(widget.status),
    };
    final label = switch (widget.status) {
      SyncStatus.synced => AppStrings.statusSynced,
      SyncStatus.pending => AppStrings.statusPending,
      SyncStatus.syncing => AppStrings.statusSyncing,
      SyncStatus.failed => AppStrings.statusFailed,
    };
    final icon = switch (widget.status) {
      SyncStatus.synced => AppIcons.check,
      SyncStatus.pending => AppIcons.clock,
      SyncStatus.syncing => AppIcons.sync,
      SyncStatus.failed => AppIcons.alert,
    };
    Widget mark = AppIcon(
      icon: icon,
      size: widget.compact ? 16 : 18,
      color: color,
      semanticsLabel: label,
    );
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (widget.status == SyncStatus.syncing && !reduceMotion) {
      mark = RotationTransition(turns: _spin, child: mark);
    } else if (widget.status == SyncStatus.synced && !reduceMotion) {
      mark = FadeTransition(
        opacity: _uploadedFade,
        child: ScaleTransition(scale: _uploadedScale, child: mark),
      );
    }
    return Semantics(label: label, child: mark);
  }
}
