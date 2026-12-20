import 'package:material_ui/material_ui.dart';
import 'package:field_log/app/theme/app_colors.dart';
import 'package:field_log/app/theme/app_radius.dart';
import 'package:field_log/app/theme/app_spacing.dart';
import 'package:field_log/core/utils/visit_formatters.dart';
import 'package:field_log/features/visits/domain/entities/visit_outcome.dart';

class OutcomeSelector extends StatelessWidget {
  const OutcomeSelector({
    required this.selected,
    required this.onSelected,
    this.errorText,
    super.key,
  });

  final VisitOutcome? selected;
  final ValueChanged<VisitOutcome> onSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < VisitOutcome.values.length; i += 2)
          Padding(
            padding: EdgeInsets.only(
              bottom: i + 2 < VisitOutcome.values.length ? 8 : 0,
            ),
            child: Row(
              children: [
                for (
                  var j = i;
                  j < i + 2 && j < VisitOutcome.values.length;
                  j++
                )
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: j.isEven ? 8 : 0),
                      child: _OutcomeTile(
                        outcome: VisitOutcome.values[j],
                        selected: selected == VisitOutcome.values[j],
                        isDark: isDark,
                        onTap: () => onSelected(VisitOutcome.values[j]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (errorText != null) ...[
          AppSpacing.fieldGap,
          Text(
            errorText!,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}

class _OutcomeTile extends StatelessWidget {
  const _OutcomeTile({
    required this.outcome,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final VisitOutcome outcome;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: VisitFormatters.outcomeLabel(outcome),
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected
                ? AppColors.synced
                : (isDark ? AppColors.surfaceDark : AppColors.surface),
            borderRadius: AppRadius.md,
            border: Border.all(
              color: selected
                  ? AppColors.synced
                  : (isDark ? AppColors.dividerDark : AppColors.divider),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            child: Text(
              VisitFormatters.outcomeLabel(outcome),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.onPrimary : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
