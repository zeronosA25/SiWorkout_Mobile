import '../../core/errors/app_exception.dart';
import '../../core/utils/json_reader.dart';

/// Membungkus kegagalan parsing DTO menjadi error respons yang aman.
T decodeObject<T>(
  Object? data,
  T Function(Map<String, dynamic> json) parse,
) {
  try {
    return parse(JsonReader.asMap(data));
  } on AppException {
    rethrow;
  } catch (_) {
    throw const AppException(kind: ErrorKind.invalidResponse);
  }
}

/// Membungkus kegagalan parsing daftar DTO.
List<T> decodeList<T>(
  Object? data,
  T Function(Map<String, dynamic> json) parse,
) {
  try {
    return JsonReader.readList({'-': data}, '-')
        .map((item) => parse(JsonReader.asMap(item)))
        .toList(growable: false);
  } on AppException {
    rethrow;
  } catch (_) {
    throw const AppException(kind: ErrorKind.invalidResponse);
  }
}
