import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/routing/app_routes.dart';
import 'package:siworkout_mobile/core/routing/auth_middleware.dart';

void main() {
  group('resolveAuthRedirect', () {
    test('route terproteksi tanpa sesi diarahkan ke login', () {
      expect(
        resolveAuthRedirect(route: AppRoutes.shell, isAuthenticated: false),
        AppRoutes.login,
      );
    });

    test('route terproteksi dengan sesi tidak diarahkan', () {
      expect(
        resolveAuthRedirect(route: AppRoutes.shell, isAuthenticated: true),
        isNull,
      );
    });

    test('halaman login tetap dapat diakses tanpa sesi', () {
      expect(
        resolveAuthRedirect(route: AppRoutes.login, isAuthenticated: false),
        isNull,
      );
    });

    test('pengguna yang sudah masuk diarahkan keluar dari halaman login', () {
      expect(
        resolveAuthRedirect(route: AppRoutes.login, isAuthenticated: true),
        AppRoutes.shell,
      );
    });

    test('route tidak dikenal tanpa sesi tidak diarahkan', () {
      expect(
        resolveAuthRedirect(route: '/tidak-ada', isAuthenticated: false),
        isNull,
      );
    });

    test('route null tidak diarahkan', () {
      expect(
        resolveAuthRedirect(route: null, isAuthenticated: false),
        isNull,
      );
    });
  });

  test('daftar route terproteksi memuat app shell', () {
    expect(protectedRoutes, contains(AppRoutes.shell));
    expect(protectedRoutes, contains(AppRoutes.movementList));
    expect(protectedRoutes, contains(AppRoutes.movementDetail));
    expect(protectedRoutes, isNot(contains(AppRoutes.login)));
  });

  test('daftar gerakan dengan pola slug juga terproteksi', () {
    expect(
      resolveAuthRedirect(
        route: '/latihan/gerakan/dada',
        isAuthenticated: false,
      ),
      AppRoutes.login,
    );
    expect(
      resolveAuthRedirect(
        route: '/latihan/gerakan/dada',
        isAuthenticated: true,
      ),
      isNull,
    );
  });

  test('route dengan kedalaman berbeda tidak dianggap terproteksi', () {
    expect(
      resolveAuthRedirect(
        route: '/latihan/gerakan',
        isAuthenticated: false,
      ),
      isNull,
    );
  });

  test('detail gerakan dengan query filter juga terproteksi', () {
    expect(
      resolveAuthRedirect(
        route: '/latihan/gerakan/push-up/detail?tipe=home',
        isAuthenticated: false,
      ),
      AppRoutes.login,
    );
    expect(
      resolveAuthRedirect(
        route: '/latihan/gerakan/push-up/detail?tipe=home',
        isAuthenticated: true,
      ),
      isNull,
    );
    expect(
      AppRoutes.movementDetailPath('push-up', type: 'home'),
      '/latihan/gerakan/push-up/detail?tipe=home',
    );
  });

  test('slug dengan karakter khusus di-encode pada path detail', () {
    expect(
      AppRoutes.movementDetailPath('gerakan aneh', type: 'gym'),
      '/latihan/gerakan/gerakan%20aneh/detail?tipe=gym',
    );
    expect(
      AppRoutes.movementDetailPath('gerakan aneh'),
      '/latihan/gerakan/gerakan%20aneh/detail',
    );
  });
}
