import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_bottom_navigation_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_top_bar.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../muscles/presentation/screens/muscle_map_screen.dart';
import '../../controllers/shell_controller.dart';

/// App shell dengan empat tab utama.
///
/// Beranda dan Latihan sudah memakai data katalog; Jadwal dan Profil masih
/// placeholder sampai sprint terkait.
class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key});

  static const List<String> _titles = <String>[
    'Beranda',
    'Latihan',
    'Jadwal',
    'Profil',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShellController>();

    return Obx(() {
      final index = controller.currentIndex;

      return Scaffold(
        appBar: index == 0 ? null : AppTopBar(title: _titles[index]),
        body: SafeArea(
          top: index == 0,
          child: IndexedStack(
            index: index,
            children: const <Widget>[
              HomeScreen(),
              MuscleMapScreen(),
              _ShellPlaceholder(
                icon: Icons.calendar_today_outlined,
                title: 'Jadwal segera hadir',
                message:
                    'Daftar jadwal dan checklist akan hadir pada Sprint 5.',
              ),
              _ShellPlaceholder(
                icon: Icons.person_outline,
                title: 'Profil segera hadir',
                message: 'Profil pengguna akan hadir pada Sprint 6.',
              ),
            ],
          ),
        ),
        bottomNavigationBar: AppBottomNavigationBar(
          currentIndex: index,
          onTap: controller.selectTab,
        ),
      );
    });
  }
}

class _ShellPlaceholder extends StatelessWidget {
  const _ShellPlaceholder({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: AppSpacing.page,
      children: <Widget>[
        AppCard(
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: AppRadius.smallRadius,
                ),
                child: const Icon(
                  Icons.fitness_center,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('SiWorkout', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Design system Sprint 2',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppCard(
          padding: EdgeInsets.zero,
          child: AppEmptyState(
            icon: icon,
            title: title,
            message: message,
          ),
        ),
      ],
    );
  }
}
