import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/app/theme/app_typography.dart';
import 'package:field_log/core/constants/app_icons.dart'
    show AppIconGlyph, AppIcons;
import 'package:field_log/shared/widgets/app_icon.dart';

class StateMessageView extends StatelessWidget {
  const StateMessageView({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon = AppIcons.clock,
    super.key,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppIconGlyph icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: AppIcon(icon: icon, size: 40, color: AppColors.primary),
              ),
            ),
            AppSpacing.sectionGap,
            Text(title, style: AppTypography.title(context)),
            AppSpacing.fieldGap,
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(context),
            ),
            if (actionLabel != null && onAction != null) ...[
              AppSpacing.sectionGap,
              AdaptiveButton(onPressed: onAction, label: actionLabel!),
            ],
          ],
        ),
      ),
    );
  }
}
