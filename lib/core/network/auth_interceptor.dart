import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

/// Menambahkan header Authorization dan menangani 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    FutureOr<void> Function()? onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _onUnauthorized = onUnauthorized;

  /// Set `extra: {AuthInterceptor.skipAuthKey: true}` untuk request tanpa token.
  static const String skipAuthKey = 'skipAuth';

  final TokenStorage _tokenStorage;
  final FutureOr<void> Function()? _onUnauthorized;

  bool _handlingUnauthorized = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] == true) {
      handler.next(options);
      return;
    }

    final token = await _readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<String?> _readToken() async {
    try {
      return await _tokenStorage.readToken();
    } catch (_) {
      // Storage gagal dibaca: lanjutkan request tanpa token, biarkan server
      // menentukan (401 akan menangani sesi).
      return null;
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await _clearSession();
    }
    handler.next(err);
  }

  Future<void> _clearSession() async {
    // Sesi dihapus agar token tidak dipakai ulang. Antrean checklist (outbox)
    // tidak disentuh saat 401 (D3), tetapi outbox belum ada pada Sprint 1.
    try {
      await _tokenStorage.clearToken();
    } catch (_) {
      // Kegagalan storage tidak boleh menghalangi penanganan 401.
    }

    final callback = _onUnauthorized;
    if (callback == null || _handlingUnauthorized) {
      return;
    }

    _handlingUnauthorized = true;
    try {
      await callback();
    } finally {
      _handlingUnauthorized = false;
    }
  }
}
