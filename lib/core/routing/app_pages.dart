import 'package:get/get.dart';

import '../../features/auth/presentation/screens/login_placeholder_screen.dart';
import '../../features/muscles/bindings/movement_list_binding.dart';
import '../../features/muscles/presentation/screens/movement_list_screen.dart';
import '../../features/shell/bindings/shell_binding.dart';
import '../../features/shell/presentation/screens/app_shell_screen.dart';
import '../../features/workouts/bindings/movement_detail_binding.dart';
import '../../features/workouts/presentation/screens/movement_detail_screen.dart';
import '../session/session_manager.dart';
import 'app_routes.dart';
import 'auth_middleware.dart';

/// Daftar route aplikasi.
List<GetPage<dynamic>> createAppPages(SessionManager session) {
  return <GetPage<dynamic>>[
    GetPage<void>(
      name: AppRoutes.shell,
      page: () => const AppShellScreen(),
      binding: ShellBinding(),
      middlewares: <GetMiddleware>[AuthMiddleware(session: session)],
    ),
    GetPage<void>(
      name: AppRoutes.movementList,
      page: () => const MovementListScreen(),
      binding: MovementListBinding(),
      middlewares: <GetMiddleware>[AuthMiddleware(session: session)],
    ),
    GetPage<void>(
      name: AppRoutes.movementDetail,
      page: () => const MovementDetailScreen(),
      binding: MovementDetailBinding(),
      middlewares: <GetMiddleware>[AuthMiddleware(session: session)],
    ),
    GetPage<void>(
      name: AppRoutes.login,
      page: () => const LoginPlaceholderScreen(),
    ),
  ];
}
