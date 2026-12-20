import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/core/extensions/date_time_x.dart';
import 'package:field_log/core/utils/visit_formatters.dart';
import 'package:field_log/shared/widgets/app_icon.dart';

class TodayDateBar extends StatelessWidget {
  const TodayDateBar({
    required this.day,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final DateTime day;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isToday = day.startOfLocalDay == clock.now().startOfLocalDay;
    final label = isToday
        ? '${AppStrings.todayPrefix} · ${VisitFormatters.dayHeader(day)}'
        : VisitFormatters.dayHeader(day);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          _NavButton(onPressed: onPrevious, icon: AppIcons.chevronLeft),
          const AppIcon(
            icon: AppIcons.calendar,
            size: 18,
            color: AppColors.muted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: Text(
                label,
                key: ValueKey(label),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          _NavButton(onPressed: onNext, icon: AppIcons.chevron),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.onPressed, required this.icon});

  final VoidCallback onPressed;
  final AppIconGlyph icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(child: AppIcon(icon: icon, size: 22)),
      ),
    );
  }
}
