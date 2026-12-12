import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Memetakan kegagalan transport dan status HTTP menjadi [AppException].
class ErrorMapper {
  const ErrorMapper();

  AppException map(Object error, [StackTrace? stackTrace]) {
    if (error is AppException) {
      return error;
    }
    if (error is DioException) {
      return _fromDioException(error);
    }
    return const AppException(kind: ErrorKind.unknown);
  }

  AppException _fromDioException(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        const AppException(
          kind: ErrorKind.timeout,
        ),
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate =>
        const AppException(
          kind: ErrorKind.network,
        ),
      DioExceptionType.cancel => const AppException(kind: ErrorKind.cancelled),
      DioExceptionType.badResponse => mapStatus(
          statusCode: error.response?.statusCode,
          body: error.response?.data,
        ),
      DioExceptionType.unknown => const AppException(kind: ErrorKind.unknown),
    };
  }

  /// Memetakan status HTTP dan body respons menjadi [AppException].
  AppException mapStatus({required int? statusCode, Object? body}) {
    final payload = _asMap(body);
    final serverMessage = _readString(payload?['message']);

    return switch (statusCode) {
      401 => AppException(
          kind: ErrorKind.unauthorized,
          statusCode: 401,
          serverMessage: serverMessage,
        ),
      403 => AppException(
          kind: ErrorKind.forbidden,
          statusCode: 403,
          serverMessage: serverMessage,
        ),
      404 => AppException(
          kind: ErrorKind.notFound,
          statusCode: 404,
          serverMessage: serverMessage,
        ),
      422 => AppException(
          kind: ErrorKind.validation,
          statusCode: 422,
          fieldErrors: _readFieldErrors(payload?['errors']),
          serverMessage: serverMessage,
        ),
      429 => AppException(
          kind: ErrorKind.rateLimit,
          statusCode: 429,
          serverMessage: serverMessage,
        ),
      final int code when code >= 500 => AppException(
          kind: ErrorKind.server,
          statusCode: code,
          serverMessage: serverMessage,
        ),
      _ => AppException(
          kind: ErrorKind.unknown,
          statusCode: statusCode,
          serverMessage: serverMessage,
        ),
    };
  }

  static Map<String, Object?>? _asMap(Object? body) {
    if (body is Map<String, Object?>) {
      return body;
    }
    if (body is Map) {
      return body.map((key, value) => MapEntry(key.toString(), value));
    }
    return null;
  }

  static String? _readString(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    return null;
  }

  static Map<String, List<String>> _readFieldErrors(Object? errors) {
    if (errors is! Map) {
      return const <String, List<String>>{};
    }
    final result = <String, List<String>>{};
    for (final entry in errors.entries) {
      final value = entry.value;
      if (value is List) {
        result[entry.key.toString()] = value.map((e) => e.toString()).toList();
      } else if (value is String) {
        result[entry.key.toString()] = <String>[value];
      }
    }
    return result;
  }
}
