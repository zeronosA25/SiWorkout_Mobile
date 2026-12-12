import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/routing/app_pages.dart';
import 'core/routing/app_routes.dart';
import 'core/session/session_manager.dart';

/// Root widget aplikasi.
class SiWorkoutApp extends StatelessWidget {
  const SiWorkoutApp({required this.session, super.key});

  final SessionManager session;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SiWorkout',
      debugShowCheckedModeBanner: false,
      theme: _buildPlaceholderTheme(),
      initialRoute: session.isAuthenticated ? AppRoutes.shell : AppRoutes.login,
      getPages: createAppPages(session),
    );
  }
}

/// Tema sementara, bukan design system final (Sprint 2).
ThemeData _buildPlaceholderTheme() {
  const navy = Color(0xFF0B1D33);

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navy,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: navy,
  );
}
