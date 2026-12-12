import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/movement_type.dart';

/// Filter dua pilihan Gym/Home.
class MovementTypeFilter extends StatelessWidget {
  const MovementTypeFilter({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final MovementType selected;
  final ValueChanged<MovementType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mediumRadius,
        border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _FilterOption(
              label: 'Gym',
              selected: selected == MovementType.gym,
              onTap: () => onChanged(MovementType.gym),
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: _FilterOption(
              label: 'Home',
              selected: selected == MovementType.home,
              onTap: () => onChanged(MovementType.home),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterOption extends StatelessWidget {
  const _FilterOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: AppRadius.smallRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  color: selected ? AppColors.onAccent : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
