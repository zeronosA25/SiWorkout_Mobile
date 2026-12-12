import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/data/models/muscle.dart';
import 'package:siworkout_mobile/data/models/muscle_detail.dart';
import 'package:siworkout_mobile/data/providers/muscle_remote_provider.dart';

/// Provider otot palsu untuk unit dan widget test.
class FakeMuscleRemoteProvider implements MuscleRemoteProvider {
  FakeMuscleRemoteProvider({
    this.muscles = const <Muscle>[],
    this.details = const <String, MuscleDetail>{},
    this.musclesError,
    this.detailError,
    this.onFetchMuscles,
    this.onFetchMuscle,
  });

  List<Muscle> muscles;
  Map<String, MuscleDetail> details;
  Object? musclesError;
  Object? detailError;
  Future<List<Muscle>> Function()? onFetchMuscles;
  Future<MuscleDetail> Function(String slug)? onFetchMuscle;

  int musclesCalls = 0;
  final List<String> detailCalls = <String>[];

  @override
  Future<List<Muscle>> fetchMuscles() async {
    musclesCalls++;
    final handler = onFetchMuscles;
    if (handler != null) {
      return handler();
    }
    final failure = musclesError;
    if (failure != null) {
      throw failure;
    }
    return muscles;
  }

  @override
  Future<MuscleDetail> fetchMuscle(String slug) async {
    detailCalls.add(slug);
    final handler = onFetchMuscle;
    if (handler != null) {
      return handler(slug);
    }
    final failure = detailError;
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
