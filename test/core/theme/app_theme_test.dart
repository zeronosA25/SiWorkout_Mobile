import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_colors.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    final theme = AppTheme.dark;

    test('memakai skema gelap dan warna inti SiWorkout', () {
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.surface, AppColors.surface);
      expect(theme.colorScheme.error, AppColors.danger);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.colorScheme.outline, AppColors.border);
    });

    test('tipografi memakai warna teks yang benar', () {
      expect(theme.textTheme.bodyLarge?.color, AppColors.textPrimary);
      expect(theme.textTheme.bodyMedium?.color, AppColors.textSecondary);
      expect(theme.textTheme.headlineSmall?.color, AppColors.textPrimary);
      expect(theme.textTheme.headlineSmall?.fontWeight, FontWeight.w700);
    });

    test('tema input, tombol, dan navigasi diterapkan', () {
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.inputDecorationTheme.fillColor, AppColors.surface);
      expect(
        theme.filledButtonTheme.style?.backgroundColor?.resolve(
          <WidgetState>{},
        ),
        AppColors.primary,
      );
      expect(
        theme.bottomNavigationBarTheme.selectedItemColor,
        AppColors.primary,
      );
      expect(
        theme.bottomNavigationBarTheme.backgroundColor,
        AppColors.surface,
      );
      expect(
          theme.bottomNavigationBarTheme.type, BottomNavigationBarType.fixed);
    });
  });
}
