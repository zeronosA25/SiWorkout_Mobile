import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../session/session_manager.dart';
import 'app_routes.dart';

/// Route yang membutuhkan sesi aktif.
const Set<String> protectedRoutes = <String>{AppRoutes.shell};

/// Menentukan redirect route berdasarkan status sesi.
///
/// Dipisahkan dari middleware agar mudah diuji tanpa membangun widget tree.
String? resolveAuthRedirect({
  required String? route,
  required bool isAuthenticated,
}) {
  if (route == null) {
    return null;
  }
  if (isAuthenticated) {
    return route == AppRoutes.login ? AppRoutes.shell : null;
  }
  return protectedRoutes.contains(route) ? AppRoutes.login : null;
}

/// Guard route berbasis GetX.
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware({required this.session});

  final SessionManager session;

  @override
  RouteSettings? redirect(String? route) {
    final target = resolveAuthRedirect(
      route: route,
      isAuthenticated: session.isAuthenticated,
    );
    if (target == null) {
      return null;
    }
    return RouteSettings(name: target);
  }
}
