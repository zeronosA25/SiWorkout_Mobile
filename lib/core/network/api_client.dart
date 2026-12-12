import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../errors/error_mapper.dart';
import '../storage/token_storage.dart';
import 'api_response.dart';
import 'auth_interceptor.dart';
import 'envelope_adapter.dart';
import 'safe_log_interceptor.dart';

/// Satu instance Dio untuk seluruh aplikasi.
///
/// Tanggung jawab: konfigurasi transport, interceptor, normalisasi envelope,
/// dan pemetaan error. Repository memakai kelas ini, bukan Dio langsung.
class ApiClient {
  ApiClient({
    required AppConfig config,
    required TokenStorage tokenStorage,
    Future<void> Function()? onUnauthorized,
    ErrorMapper errorMapper = const ErrorMapper(),
    EnvelopeAdapter envelopeAdapter = const EnvelopeAdapter(),
    bool enableLogging = kDebugMode,
  })  : _errorMapper = errorMapper,
        _envelopeAdapter = envelopeAdapter,
        dio = Dio(
          BaseOptions(
            baseUrl: config.normalizedBaseUrl,
            connectTimeout: config.connectTimeout,
            receiveTimeout: config.receiveTimeout,
            headers: const <String, Object?>{
              'Accept': 'application/json',
            },
            contentType: Headers.jsonContentType,
          ),
        ) {
    dio.interceptors.addAll(<Interceptor>[
      SafeLogInterceptor(enabled: enableLogging && !kReleaseMode),
      AuthInterceptor(
        tokenStorage: tokenStorage,
        onUnauthorized: onUnauthorized,
      ),
    ]);
  }

  final Dio dio;
  final ErrorMapper _errorMapper;
  final EnvelopeAdapter _envelopeAdapter;

  /// Mengirim request dan mengembalikan respons yang sudah dinormalisasi.
  ///
  /// Semua kegagalan dilempar sebagai [AppException].
  Future<ApiResponse<T>> request<T>(
    String path, {
    required T Function(Object? data) decode,
    String method = 'GET',
    Object? body,
    Map<String, Object?>? query,
    Map<String, Object?>? extra,
  }) async {
    try {
      final response = await dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, extra: extra),
      );
      return _envelopeAdapter.adapt<T>(response.data, decode: decode);
    } catch (error, stackTrace) {
      throw _errorMapper.map(error, stackTrace);
    }
  }
}
