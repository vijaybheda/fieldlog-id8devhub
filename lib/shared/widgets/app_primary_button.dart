import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: AdaptiveButton(
        onPressed: isLoading ? null : onPressed,
        enabled: !isLoading && onPressed != null,
        label: isLoading ? ' ' : label,
        color: isDark ? AppColors.ctaDark : AppColors.cta,
        textColor: isDark ? AppColors.onCtaDark : AppColors.onCta,
        size: AdaptiveButtonSize.large,
        style: AdaptiveButtonStyle.filled,
        useNative: true,
      ),
    );
  }
}
