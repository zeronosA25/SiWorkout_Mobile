import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_error_state.dart';
import '../../../../shared/widgets/app_loading_state.dart';
import '../../../shell/controllers/shell_controller.dart';
import '../../controllers/home_controller.dart';
import '../widgets/home_hero_card.dart';
import '../widgets/home_stat_card.dart';

/// Beranda dengan statistik katalog dan akses cepat.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final shell = Get.find<ShellController>();

    return Obx(() {
      final error = controller.error.value;
      if (error != null) {
        return ListView(
          padding: AppSpacing.page,
          children: <Widget>[
            const SizedBox(height: AppSpacing.xxl),
            AppErrorState(
              message: error.message,
              onRetry: () => controller.load(refresh: true),
            ),
          ],
        );
      }

      final stats = controller.stats.value;
      if (controller.isLoading.value && stats == null) {
        return const Center(
          child: AppLoadingState(message: 'Memuat beranda...'),
        );
      }

      final textTheme = Theme.of(context).textTheme;

      return ListView(
        padding: AppSpacing.page,
        children: <Widget>[
          const _HomeHeader(),
          const SizedBox(height: AppSpacing.xl),
          Text('Halo!', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Siap semangat latihan hari ini?',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: HomeStatCard(
                  icon: Icons.fitness_center,
                  value: '${stats?.totalMovements ?? 0}',
                  label: 'Gerakan',
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: HomeStatCard(
                  icon: Icons.accessibility_new,
                  value: '${stats?.totalMuscles ?? 0}',
                  label: 'Otot',
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: HomeStatCard(
                  icon: Icons.calendar_month_outlined,
                  value: '${stats?.totalSchedules ?? 0}',
                  label: 'Jadwal',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          HomeHeroCard(onTap: () => shell.selectTab(1)),
          const SizedBox(height: AppSpacing.xl),
          Text('Akses Cepat', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: _QuickAccessCard(
                  icon: Icons.accessibility_new,
                  label: 'Peta Tubuh',
                  onTap: () => shell.selectTab(1),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _QuickAccessCard(
                  icon: Icons.calendar_month_outlined,
                  label: 'Jadwal',
                  onTap: () => shell.selectTab(2),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _QuickAccessCard(
                  icon: Icons.person_outline,
                  label: 'Profil',
                  onTap: () => shell.selectTab(3),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      );
    });
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          child: const Icon(
            Icons.fitness_center,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text('SiWorkout', style: textTheme.titleLarge),
      ],
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onTap,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: AppColors.primary, size: 26),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
