import '../../core/utils/json_reader.dart';
import 'movement_summary.dart';
import 'muscle.dart';

/// Detail otot beserta gerakan yang sudah dipublikasikan.
///
/// Endpoint Laravel `GET /api/muscles/{slug}` hanya mengembalikan workout
/// dengan `is_published = true`. Aplikasi tidak melakukan filter tambahan.
class MuscleDetail {
  const MuscleDetail({
    required this.muscle,
    required this.workouts,
  });

  factory MuscleDetail.fromJson(Map<String, dynamic> json) {
    final rawWorkouts = json['workouts'];
    final workouts = rawWorkouts == null
        ? const <MovementSummary>[]
        : JsonReader.readList(json, 'workouts')
            .map(
              (item) => MovementSummary.fromJson(JsonReader.asMap(item)),
            )
            .toList(growable: false);

    return MuscleDetail(
      muscle: Muscle.fromJson(json),
      workouts: workouts,
    );
  }

  final Muscle muscle;
  final List<MovementSummary> workouts;

  int get id => muscle.id;
  String get name => muscle.name;
  String get slug => muscle.slug;
  String? get description => muscle.description;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      ...muscle.toJson(),
      'workouts': workouts.map((workout) => workout.toJson()).toList(),
    };
  }
}
