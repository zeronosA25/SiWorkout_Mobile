import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';

/// Bar navigasi bawah untuk berpindah gerakan sebelumnya/berikutnya.
class MovementNavigationBar extends StatelessWidget {
  const MovementNavigationBar({
    required this.onPrevious,
    required this.onNext,
    this.hasPrevious = false,
    this.hasNext = false,
    super.key,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool hasPrevious;
  final bool hasNext;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: 'Sebelumnya',
                  icon: Icons.arrow_back,
                  variant: AppButtonVariant.outline,
                  onPressed: hasPrevious ? onPrevious : null,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Selanjutnya',
                  icon: Icons.arrow_forward,
                  onPressed: hasNext ? onNext : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
