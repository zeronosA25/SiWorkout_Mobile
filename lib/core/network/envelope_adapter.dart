import '../errors/app_exception.dart';
import 'api_response.dart';

/// Menormalisasi envelope respons sesuai keputusan D2.
///
/// Format yang didukung:
/// 1. Target BRD: `{data, meta, message}`.
/// 2. Laravel saat ini: `{success, data}`.
///
/// Aturan:
/// - `success == false` dipetakan menjadi error.
/// - `meta` dan `message` opsional.
/// - Body yang tidak berbentuk objek atau tidak memiliki `data` dianggap
///   respons tidak valid.
class EnvelopeAdapter {
  const EnvelopeAdapter();

  ApiResponse<T> adapt<T>(
    Object? body, {
    required T Function(Object? data) decode,
  }) {
    final payload = _asMap(body);
    if (payload == null) {
      throw const AppException(kind: ErrorKind.invalidResponse);
    }

    if (payload['success'] == false) {
      throw AppException(
        kind: ErrorKind.invalidResponse,
        serverMessage: _readString(payload['message']),
      );
    }

    if (!payload.containsKey('data')) {
      throw const AppException(kind: ErrorKind.invalidResponse);
    }

    return ApiResponse<T>(
      data: decode(payload['data']),
      meta: _asMap(payload['meta']),
      message: _readString(payload['message']),
    );
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((key, entry) => MapEntry(key.toString(), entry));
    }
    return null;
  }

  static String? _readString(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    return null;
  }
}
