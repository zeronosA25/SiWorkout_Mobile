import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/data/models/workout_detail.dart';
import 'package:siworkout_mobile/data/providers/workout_remote_provider.dart';

/// Provider detail gerakan palsu untuk unit dan widget test.
class FakeWorkoutRemoteProvider implements WorkoutRemoteProvider {
  FakeWorkoutRemoteProvider({
    this.details = const <String, WorkoutDetail>{},
    this.error,
    this.onFetch,
  });

  Map<String, WorkoutDetail> details;
  Object? error;
  Future<WorkoutDetail> Function(String slug)? onFetch;

  final List<String> calls = <String>[];

  @override
  Future<WorkoutDetail> fetchWorkout(String slug) async {
    calls.add(slug);

    final handler = onFetch;
    if (handler != null) {
      return handler(slug);
    }

    final failure = error;
    if (failure != null) {
      throw failure;
    }

    final detail = details[slug];
    if (detail == null) {
      throw const AppException(kind: ErrorKind.notFound);
    }
    return detail;
  }
}
