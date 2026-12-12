import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Mencetak log request/response tanpa membocorkan data sensitif.
///
/// Interceptor ini nonaktif secara default dan hanya diaktifkan pada build
/// debug. Header dan field sensitif selalu diredaksi.
class SafeLogInterceptor extends Interceptor {
  SafeLogInterceptor({this.enabled = false, void Function(String)? logger})
      : _logger = logger ?? debugPrint;

  final bool enabled;
  final void Function(String) _logger;

  static const String redacted = '[REDACTED]';

  static const Set<String> _sensitiveKeys = <String>{
    'authorization',
    'cookie',
    'set-cookie',
    'token',
    'access_token',
    'refresh_token',
    'password',
    'password_confirmation',
    'secret',
    'api-key',
    'apikey',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled) {
      _logger('→ ${options.method} ${options.uri}');
      _logger('  headers: ${sanitize(options.headers)}');
      if (options.data != null) {
        _logger('  body: ${sanitize(options.data)}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(
      Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (enabled) {
      _logger(
        '← ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.uri}',
      );
      _logger('  data: ${sanitize(response.data)}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      _logger(
        '✕ ${err.response?.statusCode} ${err.requestOptions.method} '
        '${err.requestOptions.uri}',
      );
    }
    handler.next(err);
  }

  /// Menyalin struktur data sambil meredaksi nilai sensitif.
  static Object? sanitize(Object? value) => _sanitize(value, 0);

  static Object? _sanitize(Object? value, int depth) {
    if (depth > 4) {
      return '…';
    }
    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries)
          entry.key.toString(): _isSensitive(entry.key.toString())
              ? redacted
              : _sanitize(entry.value, depth + 1),
      };
    }
    if (value is Iterable) {
      return value.map((item) => _sanitize(item, depth + 1)).toList();
    }
    return value;
  }

  static bool _isSensitive(String key) {
    final normalized = key.toLowerCase();
    return _sensitiveKeys.contains(normalized) ||
        normalized.contains('password');
  }
}
