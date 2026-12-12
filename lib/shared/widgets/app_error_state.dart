import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'app_button.dart';

/// Tampilan kegagalan dengan aksi coba lagi opsional.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    this.title = 'Terjadi kesalahan',
    this.message,
    this.icon = Icons.error_outline,
    this.retryLabel = 'Coba lagi',
    this.onRetry,
    super.key,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 48, color: AppColors.danger),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          if (message != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: retryLabel,
            onPressed: onRetry,
            icon: Icons.refresh,
            variant: AppButtonVariant.outline,
            expand: false,
          ),
        ],
      ),
    );
  }
}
