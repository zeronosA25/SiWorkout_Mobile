import '../../core/utils/json_reader.dart';
import 'movement_type.dart';

/// Ringkasan gerakan dari `workouts` pada endpoint detail otot.
class MovementSummary {
  const MovementSummary({
    required this.id,
    required this.title,
    required this.slug,
    required this.type,
    this.description,
    this.image,
  });

  factory MovementSummary.fromJson(Map<String, dynamic> json) {
    return MovementSummary(
      id: JsonReader.readInt(json, 'id'),
      title: JsonReader.readString(json, 'title'),
      slug: JsonReader.readString(json, 'slug'),
      type: MovementType.fromJson(json['type']),
      description: JsonReader.readNullableString(json, 'description'),
      image: JsonReader.readNullableString(json, 'image'),
    );
  }

  final int id;
  final String title;
  final String slug;
  final MovementType type;
  final String? description;

  /// Nilai mentah dari API. Endpoint detail otot saat ini mengembalikan path
  /// relatif, sehingga tidak selalu bisa dipakai langsung oleh Image.network.
  final String? image;

  /// URL gambar yang aman dipakai klien.
  ///
  /// Hanya URL absolut http/https yang dikembalikan. Path relatif dibiarkan
  /// null dan ditampilkan sebagai placeholder oleh UI.
  String? get imageUrl {
    final value = image?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme) {
      return null;
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return null;
    }
    return value;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'slug': slug,
      'type': type.apiValue,
      'description': description,
      'image': image,
    };
  }
}
