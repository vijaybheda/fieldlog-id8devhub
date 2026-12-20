import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_radius.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/core/constants/app_icons.dart';
import 'package:field_log/core/constants/app_strings.dart';
import 'package:field_log/core/utils/visit_formatters.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';
import 'package:field_log/shared/widgets/app_icon.dart';

class TodayFilters extends StatelessWidget {
  const TodayFilters({
    required this.query,
    required this.outcomeFilter,
    required this.onQuery,
    required this.onOutcome,
    super.key,
  });

  final String query;
  final VisitOutcome? outcomeFilter;
  final ValueChanged<String> onQuery;
  final ValueChanged<VisitOutcome?> onOutcome;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdaptiveTextField(
            placeholder: AppStrings.searchHint,
            onChanged: onQuery,
            prefixIcon: const Padding(
              padding: EdgeInsets.all(10),
              child: AppIcon(icon: AppIcons.search, size: 20),
            ),
            decoration: InputDecoration(
              hintText: AppStrings.searchHint,
              filled: true,
              fillColor: isDark ? AppColors.surfaceDark : AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: AppRadius.pill,
                borderSide: BorderSide(
                  color: isDark ? AppColors.dividerDark : AppColors.divider,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.pill,
                borderSide: BorderSide(
                  color: isDark ? AppColors.dividerDark : AppColors.divider,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: AppStrings.filterAll,
                  selected: outcomeFilter == null,
                  onTap: () => onOutcome(null),
                ),
                for (final outcome in VisitOutcome.values) ...[
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: VisitFormatters.outcomeLabel(outcome),
                    selected: outcomeFilter == outcome,
                    onTap: () => onOutcome(outcome),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.ctaDark : AppColors.cta)
              : (isDark ? AppColors.surfaceDark : AppColors.surface),
          borderRadius: AppRadius.pill,
          border: Border.all(
            color: selected
                ? Colors.transparent
                : (isDark ? AppColors.dividerDark : AppColors.divider),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected
                  ? (isDark ? AppColors.onCtaDark : AppColors.onCta)
                  : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
