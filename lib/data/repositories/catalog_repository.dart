import '../models/catalog_stats.dart';
import '../models/muscle_detail.dart';
import '../models/schedule_summary.dart';
import '../providers/schedule_remote_provider.dart';
import 'muscle_repository.dart';

/// Menghitung statistik katalog dari endpoint yang tersedia.
///
/// Request mengikuti jumlah otot aktual: 1 daftar otot + N detail otot +
/// 1 daftar template jadwal. Tidak ada asumsi jumlah otot.
class CatalogRepository {
  CatalogRepository({
    required MuscleRepository muscleRepository,
    required ScheduleRemoteProvider scheduleRemoteProvider,
  })  : _muscleRepository = muscleRepository,
        _scheduleRemoteProvider = scheduleRemoteProvider;

  final MuscleRepository _muscleRepository;
  final ScheduleRemoteProvider _scheduleRemoteProvider;

  CatalogStats? _stats;
  Future<CatalogStats>? _request;

  Future<CatalogStats> loadStats({bool refresh = false}) {
    final inFlight = _request;
    if (inFlight != null) {
      return inFlight;
    }

    final cached = _stats;
    if (!refresh && cached != null) {
      return Future<CatalogStats>.value(cached);
    }

    final request = _load(refresh: refresh).then((value) {
      _stats = value;
      return value;
    }).whenComplete(() {
      _request = null;
    });

    _request = request;
    return request;
  }

  Future<CatalogStats> _load({required bool refresh}) async {
    final muscles = await _muscleRepository.fetchMuscles(refresh: refresh);

    final detailsFuture = Future.wait<MuscleDetail>(
      muscles.map(
        (muscle) => _muscleRepository.fetchMuscle(
          muscle.slug,
          refresh: refresh,
        ),
      ),
    );
    final schedulesFuture = _scheduleRemoteProvider.fetchSchedules();

    final results = await Future.wait<Object>(
      <Future<Object>>[detailsFuture, schedulesFuture],
    );
    final details = results[0] as List<MuscleDetail>;
    final schedules = results[1] as List<ScheduleSummary>;

    return CatalogStats(
      totalMovements: details.fold<int>(
        0,
        (total, detail) => total + detail.workouts.length,
      ),
      totalMuscles: muscles.length,
      totalSchedules: schedules.length,
    );
  }
}
