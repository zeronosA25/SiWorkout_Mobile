import '../../core/utils/json_reader.dart';

/// Bagian otot dari endpoint `/api/muscles`.
class Muscle {
  const Muscle({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
  });

  factory Muscle.fromJson(Map<String, dynamic> json) {
    return Muscle(
      id: JsonReader.readInt(json, 'id'),
      name: JsonReader.readString(json, 'name'),
      slug: JsonReader.readString(json, 'slug'),
      description: JsonReader.readNullableString(json, 'description'),
    );
  }

  final int id;
  final String name;
  final String slug;
  final String? description;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
    };
  }
}
