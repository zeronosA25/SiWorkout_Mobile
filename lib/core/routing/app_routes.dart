/// Nama route aplikasi.
abstract final class AppRoutes {
  /// App shell sementara (placeholder fondasi).
  static const String shell = '/';

  /// Halaman masuk sementara; autentikasi nyata ada di Sprint 6.
  static const String login = '/login';

  /// Daftar gerakan untuk satu otot.
  static const String movementList = '/latihan/gerakan/:slug';

  /// Detail satu gerakan.
  ///
  /// Query opsional `tipe=gym|home` membawa konteks filter dari Daftar
  /// Gerakan. Tanpa query tersebut, navigasi detail memakai seluruh gerakan
  /// otot.
  static const String movementDetail = '/latihan/gerakan/:slug/detail';

  /// Membentuk path detail gerakan beserta konteks filter opsional.
  static String movementDetailPath(String slug, {String? type}) {
    final base = '/latihan/gerakan/${Uri.encodeComponent(slug)}/detail';
    if (type == null || type.isEmpty) {
      return base;
    }
    return '$base?tipe=${Uri.encodeQueryComponent(type)}';
  }
}
