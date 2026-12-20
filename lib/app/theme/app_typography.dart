import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';

abstract final class AppTypography {
  static TextStyle title(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge!.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: Theme.of(context).colorScheme.onSurface,
      );

  static TextStyle rowTitle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleMedium!
      .copyWith(fontWeight: FontWeight.w600, fontSize: 18, letterSpacing: -0.2);

  static TextStyle body(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppColors.muted);

  static TextStyle caption(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(
        color: AppColors.muted,
        fontFamily: 'DejaVuSansMono',
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle clock(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!.copyWith(
        fontWeight: FontWeight.w700,
        height: 1,
        letterSpacing: -0.6,
        color: Theme.of(context).colorScheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
