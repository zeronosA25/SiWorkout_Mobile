import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Bottom navigation reusable dengan empat tab utama.
class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navigationTheme = theme.bottomNavigationBarTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: navigationTheme.backgroundColor ?? AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: navigationTheme.selectedItemColor,
        unselectedItemColor: navigationTheme.unselectedItemColor,
        selectedLabelStyle: navigationTheme.selectedLabelStyle,
        unselectedLabelStyle: navigationTheme.unselectedLabelStyle,
        selectedIconTheme: navigationTheme.selectedIconTheme,
        unselectedIconTheme: navigationTheme.unselectedIconTheme,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
            tooltip: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center_outlined),
            activeIcon: Icon(Icons.fitness_center),
            label: 'Latihan',
            tooltip: 'Latihan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Jadwal',
            tooltip: 'Jadwal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
            tooltip: 'Profil',
          ),
        ],
      ),
    );
  }
}
