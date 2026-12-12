/// Jenis kegagalan yang dikenali aplikasi.
///
/// Daftar ini mengikuti `docs/coding-conventions.md` bagian 2.7.
enum ErrorKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  rateLimit,
  server,
  cancelled,
  invalidResponse,
  unknown,
}

/// Exception aplikasi yang aman ditampilkan ke UI.
///
/// `message` selalu berupa teks aman berbahasa Indonesia. Pesan mentah dari
/// server hanya disimpan di [serverMessage] untuk keperluan log, tidak boleh
/// ditampilkan langsung (lihat coding conventions 2.7).
class AppException implements Exception {
  const AppException({
    required this.kind,
    this.statusCode,
    this.fieldErrors = const <String, List<String>>{},
    this.serverMessage,
    String? safeMessage,
  }) : _safeMessage = safeMessage;

  final ErrorKind kind;
  final int? statusCode;

  /// Error validasi per field (HTTP 422), dipetakan dari body `errors`.
  final Map<String, List<String>> fieldErrors;

  /// Pesan mentah dari server untuk log. Jangan ditampilkan ke pengguna.
  final String? serverMessage;

  final String? _safeMessage;

  /// Pesan aman untuk ditampilkan ke pengguna.
  String get message => _safeMessage ?? defaultMessage;

  String get defaultMessage {
    return switch (kind) {
      ErrorKind.network =>
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      ErrorKind.timeout =>
        'Permintaan melebihi batas waktu. Silakan coba lagi.',
      ErrorKind.unauthorized =>
        'Sesi Anda sudah berakhir. Silakan masuk kembali.',
      ErrorKind.forbidden => 'Anda tidak memiliki akses ke data ini.',
      ErrorKind.notFound => 'Data yang diminta tidak ditemukan.',
      ErrorKind.validation => 'Data yang dikirim belum valid.',
      ErrorKind.rateLimit =>
        'Terlalu banyak permintaan. Coba lagi beberapa saat lagi.',
      ErrorKind.server => 'Terjadi kesalahan pada server. Silakan coba lagi.',
      ErrorKind.cancelled => 'Permintaan dibatalkan.',
      ErrorKind.invalidResponse => 'Respons server tidak dikenali.',
      ErrorKind.unknown => 'Terjadi kesalahan yang tidak terduga.',
    };
  }

  /// Operasi aman diulang (idempoten).
  bool get isRetryable =>
      kind == ErrorKind.network ||
      kind == ErrorKind.timeout ||
      kind == ErrorKind.server;

  /// Sesi harus dihapus ketika error ini terjadi.
  bool get shouldClearSession => kind == ErrorKind.unauthorized;

  @override
  String toString() {
    return 'AppException(kind: $kind, statusCode: $statusCode, '
        'serverMessage: $serverMessage)';
  }
}
