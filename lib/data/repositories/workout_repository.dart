import '../models/workout_detail.dart';
import '../providers/workout_remote_provider.dart';

/// Satu pintu akses detail gerakan selama sesi.
///
/// Cache hanya di memori. Future yang sedang berjalan juga disimpan agar
/// navigasi sebelumnya/berikutnya tidak mengirim request ganda.
class WorkoutRepository {
  WorkoutRepository({required WorkoutRemoteProvider remote}) : _remote = remote;

  final WorkoutRemoteProvider _remote;

  final Map<String, WorkoutDetail> _details = <String, WorkoutDetail>{};
  final Map<String, Future<WorkoutDetail>> _requests =
      <String, Future<WorkoutDetail>>{};

  /// Nilai cache sinkron untuk mencegah flicker saat route detail diganti.
  WorkoutDetail? cachedWorkout(String slug) => _details[slug];

  Future<WorkoutDetail> fetchWorkout(String slug, {bool refresh = false}) {
    final inFlight = _requests[slug];
    if (inFlight != null) {
      return inFlight;
    }

    final cached = _details[slug];
    if (!refresh && cached != null) {
      return Future<WorkoutDetail>.value(cached);
    }

    final request = _remote.fetchWorkout(slug).then((value) {
      _details[slug] = value;
      return value;
    }).whenComplete(() {
      _requests.remove(slug);
    });

    _requests[slug] = request;
    return request;
  }
}
