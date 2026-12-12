import '../../core/utils/json_reader.dart';

/// Ringkasan template jadwal dari `GET /api/schedules`.
///
/// Sprint 3 hanya memakai daftar ini untuk menghitung total template.
class ScheduleSummary {
  const ScheduleSummary({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.daysPerWeek,
  });

  factory ScheduleSummary.fromJson(Map<String, dynamic> json) {
    return ScheduleSummary(
      id: JsonReader.readInt(json, 'id'),
      name: JsonReader.readString(json, 'nama_template'),
      slug: JsonReader.readString(json, 'slug'),
      description: JsonReader.readNullableString(json, 'deskripsi'),
      daysPerWeek: JsonReader.readInt(json, 'jumlah_hari_per_minggu'),
    );
  }

  final int id;
  final String name;
  final String slug;
  final String? description;
  final int daysPerWeek;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nama_template': name,
      'slug': slug,
      'deskripsi': description,
      'jumlah_hari_per_minggu': daysPerWeek,
    };
  }
}
