import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../session/session_manager.dart';
import 'app_routes.dart';

/// Route yang membutuhkan sesi aktif.
///
/// Pola dengan segmen `:slug` dicocokkan terhadap route aktual.
const Set<String> protectedRoutes = <String>{
  AppRoutes.shell,
  AppRoutes.movementList,
  AppRoutes.movementDetail,
};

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
  return isProtectedRoute(route) ? AppRoutes.login : null;
}

/// True jika route aktual cocok dengan salah satu pola terproteksi.
bool isProtectedRoute(String route) {
  return protectedRoutes.any((pattern) => _matchesPattern(pattern, route));
}

bool _matchesPattern(String pattern, String route) {
  // Middleware menerima nama route apa adanya, termasuk query string.
  // Bandingkan hanya path agar `/detail?tipe=gym` tetap terproteksi.
  final path = Uri.tryParse(route)?.path ?? route;
  if (pattern == path) {
    return true;
  }

  final patternSegments = pattern.split('/');
  final routeSegments = path.split('/');
  if (patternSegments.length != routeSegments.length) {
    return false;
  }

  for (var index = 0; index < patternSegments.length; index++) {
    final expected = patternSegments[index];
    if (expected.startsWith(':') && expected.length > 1) {
      continue;
    }
    if (expected != routeSegments[index]) {
      return false;
    }
  }
  return true;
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
