/// Konfigurasi runtime aplikasi.
///
/// Semua nilai dibaca dari satu tempat. Base URL hanya boleh diubah lewat
/// `--dart-define`, tidak boleh ditulis ulang di file lain (D5).
class AppConfig {
  const AppConfig({
    this.apiBaseUrl = defaultApiBaseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
  });

  /// Membaca konfigurasi dari `--dart-define`.
  ///
  /// Default memakai path `/api` sesuai D5. Untuk berpindah ke `/api/v1` cukup
  /// jalankan aplikasi dengan `--dart-define=API_BASE_URL=.../api/v1`, tanpa
  /// mengubah kode.
  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: defaultApiBaseUrl,
      ),
      connectTimeout: Duration(
        seconds: int.fromEnvironment(
          'API_CONNECT_TIMEOUT_SECONDS',
          defaultValue: 15,
        ),
      ),
      receiveTimeout: Duration(
        seconds: int.fromEnvironment(
          'API_RECEIVE_TIMEOUT_SECONDS',
          defaultValue: 30,
        ),
      ),
    );
  }

  /// Default development: Android emulator menuju Laravel lokal, path `/api`.
  static const String defaultApiBaseUrl = 'http://10.0.2.2:8000/api';

  final String apiBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Base URL tanpa garis miring di akhir agar penggabungan path konsisten.
  String get normalizedBaseUrl {
    final trimmed = apiBaseUrl.trim();
    if (trimmed.isEmpty) {
      return trimmed;
    }
    return trimmed.replaceFirst(RegExp(r'/+$'), '');
  }

  /// True jika konfigurasi layak dipakai untuk request.
  bool get isValid => normalizedBaseUrl.isNotEmpty;
}
