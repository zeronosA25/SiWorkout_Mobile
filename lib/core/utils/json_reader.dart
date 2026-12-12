/// Helper pembacaan JSON yang ketat untuk DTO.
///
/// Semua kegagalan tipe dilempar sebagai [FormatException] agar lapisan data
/// dapat memetakannya menjadi respons API yang tidak valid.
abstract final class JsonReader {
  static Map<String, dynamic> asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (key, entry) => MapEntry(key.toString(), entry),
      );
    }
    throw const FormatException('Objek JSON tidak valid.');
  }

  static int readInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    throw FormatException('Field "$key" harus berupa angka.');
  }

  static String readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw FormatException('Field "$key" harus berupa teks.');
  }

  static String? readNullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : value;
    }
    throw FormatException('Field "$key" harus berupa teks atau null.');
  }

  static List<Object?> readList(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is List) {
      return value;
    }
    throw FormatException('Field "$key" harus berupa daftar.');
  }
}
