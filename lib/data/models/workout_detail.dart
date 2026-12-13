import '../../core/utils/json_reader.dart';
import 'movement_type.dart';
import 'muscle.dart';

/// Detail gerakan dari endpoint `GET /api/workouts/{slug}`.
///
/// `guide` dan `common_mistakes` masih berupa HTML dari CMS. Model menyimpan
/// nilai mentah; keputusan renderer dilakukan oleh lapisan UI (D9).
class WorkoutDetail {
  const WorkoutDetail({
    required this.id,
    required this.title,
    required this.slug,
    required this.type,
    this.description,
    this.guideHtml,
    this.commonMistakesHtml,
    this.videoUrl,
    this.videoId,
    this.image,
    this.muscleGroup,
    this.equipmentNames = const <String>[],
  });

  factory WorkoutDetail.fromJson(Map<String, dynamic> json) {
    final rawMuscleGroup = json['muscle_group'];
    final muscleGroup = rawMuscleGroup == null
        ? null
        : Muscle.fromJson(JsonReader.asMap(rawMuscleGroup));

    return WorkoutDetail(
      id: JsonReader.readInt(json, 'id'),
      title: JsonReader.readString(json, 'title'),
      slug: JsonReader.readString(json, 'slug'),
      type: MovementType.fromJson(json['type']),
      description: JsonReader.readNullableString(json, 'description'),
      guideHtml: JsonReader.readNullableString(json, 'guide'),
      commonMistakesHtml: JsonReader.readNullableString(
        json,
        'common_mistakes',
      ),
      videoUrl: JsonReader.readNullableString(json, 'video_url'),
      videoId: _readVideoId(json),
      image: JsonReader.readNullableString(json, 'image'),
      muscleGroup: muscleGroup,
      equipmentNames: _readEquipmentNames(json),
    );
  }

  static final RegExp _videoIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static String? _readVideoId(Map<String, dynamic> json) {
    final value = JsonReader.readNullableString(json, 'video_id');
    if (value == null || !_videoIdPattern.hasMatch(value)) {
      return null;
    }
    return value;
  }

  /// Equipment tetap diparse agar kontrak API utuh, tetapi belum dirender
  /// pada Sprint 4.
  static List<String> _readEquipmentNames(Map<String, dynamic> json) {
    final raw = json['equipments'];
    if (raw is! List) {
      return const <String>[];
    }

    final names = <String>[];
    for (final item in raw) {
      if (item is! Map) {
        continue;
      }
      final name = item['name'];
      if (name is String && name.trim().isNotEmpty) {
        names.add(name);
      }
    }
    return List<String>.unmodifiable(names);
  }

  final int id;
  final String title;
  final String slug;
  final MovementType type;
  final String? description;

  /// HTML mentah dari CMS. Jangan diasumsikan memiliki struktur tertentu.
  final String? guideHtml;

  /// HTML mentah dari CMS. Jangan diasumsikan memiliki struktur tertentu.
  final String? commonMistakesHtml;

  final String? videoUrl;

  /// Hanya berisi ID YouTube 11 karakter yang sudah divalidasi.
  final String? videoId;

  /// Nilai mentah dari API.
  final String? image;

  final Muscle? muscleGroup;

  /// Nama equipment dari API. Tidak dirender pada Sprint 4.
  final List<String> equipmentNames;

  bool get hasDescription => description != null;
  bool get hasGuide => guideHtml != null;
  bool get hasCommonMistakes => commonMistakesHtml != null;
  bool get hasVideo => videoId != null;
  bool get hasImage => imageUrl != null;

  /// URL gambar yang aman dipakai klien.
  ///
  /// Hanya URL absolut http/https yang dikembalikan. Path relatif tetap
  /// ditampilkan sebagai placeholder oleh UI.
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
      'guide': guideHtml,
      'common_mistakes': commonMistakesHtml,
      'video_url': videoUrl,
      'video_id': videoId,
      'image': image,
      'muscle_group': muscleGroup?.toJson(),
      'equipments': equipmentNames
          .map((name) => <String, dynamic>{'name': name})
          .toList(),
    };
  }
}
