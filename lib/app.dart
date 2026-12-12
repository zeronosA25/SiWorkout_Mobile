import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/routing/app_pages.dart';
import 'core/routing/app_routes.dart';
import 'core/session/session_manager.dart';
import 'core/theme/app_theme.dart';

/// Root widget aplikasi.
class SiWorkoutApp extends StatelessWidget {
  const SiWorkoutApp({required this.session, super.key});

  final SessionManager session;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SiWorkout',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: session.isAuthenticated ? AppRoutes.shell : AppRoutes.login,
      getPages: createAppPages(session),
    );
  }
}
