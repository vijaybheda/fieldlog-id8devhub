import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_radius.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  if (PlatformInfo.isIOS) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (context) {
        final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
        return Align(
          alignment: Alignment.bottomCenter,
          child: AdaptiveBlurView(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: ColoredBox(
              color: (isDark ? AppColors.surfaceDark : AppColors.surface)
                  .withValues(alpha: 0.92),
              child: SafeArea(top: false, child: builder(context)),
            ),
          ),
        );
      },
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(child: builder(context)),
  );
}

class AppSheetGrabber extends StatelessWidget {
  const AppSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    if (!PlatformInfo.isIOS) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.muted.withValues(alpha: 0.35),
            borderRadius: AppRadius.pill,
          ),
          child: const SizedBox(width: 36, height: 5),
        ),
      ),
    );
  }
}
