/// Nama route aplikasi.
abstract final class AppRoutes {
  /// App shell sementara (placeholder fondasi).
  static const String shell = '/';

  /// Halaman masuk sementara; autentikasi nyata ada di Sprint 6.
  static const String login = '/login';

  /// Daftar gerakan untuk satu otot.
  static const String movementList = '/latihan/gerakan/:slug';
}
