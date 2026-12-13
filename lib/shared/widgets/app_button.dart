import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';

/// Varian visual tombol aplikasi.
enum AppButtonVariant { primary, outline, danger }

/// Tombol reusable dengan state loading dan disabled.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  bool get _isEnabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
          onPressed: _isEnabled ? onPressed : null,
          child: content,
        ),
      AppButtonVariant.outline => OutlinedButton(
          onPressed: _isEnabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            disabledForegroundColor: AppColors.textSecondary,
            side: const BorderSide(color: AppColors.border),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.mediumRadius,
            ),
          ),
          child: content,
        ),
      AppButtonVariant.danger => FilledButton(
          onPressed: _isEnabled ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.onAccent,
            disabledBackgroundColor: AppColors.danger.withOpacity(0.35),
            disabledForegroundColor: AppColors.textSecondary,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.mediumRadius,
            ),
          ),
          child: content,
        ),
    };

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: isLoading ? label : null,
      child: SizedBox(
        width: expand ? double.infinity : null,
        child: button,
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading) {
      return ExcludeSemantics(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _isEnabled ? _foregroundColor : AppColors.textSecondary,
          ),
        ),
      );
    }

    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    );

    if (icon == null) {
      return text;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.xs),
        // Fleksibel agar label panjang tidak overflow pada layar sempit.
        Flexible(child: text),
      ],
    );
  }

  Color get _foregroundColor {
    return switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => AppColors.onAccent,
      AppButtonVariant.outline => AppColors.textPrimary,
    };
  }
}
