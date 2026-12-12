import '../models/muscle.dart';
import '../models/muscle_detail.dart';
import '../providers/muscle_remote_provider.dart';

/// Satu pintu akses data katalog otot selama sesi.
///
/// Cache hanya di memori. Future yang sedang berjalan juga disimpan agar
/// Beranda dan tab Latihan tidak mengirim request yang sama bersamaan.
class MuscleRepository {
  MuscleRepository({required MuscleRemoteProvider remote}) : _remote = remote;

  final MuscleRemoteProvider _remote;

  List<Muscle>? _muscles;
  final Map<String, MuscleDetail> _details = <String, MuscleDetail>{};
  Future<List<Muscle>>? _musclesRequest;
  final Map<String, Future<MuscleDetail>> _detailRequests =
      <String, Future<MuscleDetail>>{};

  Future<List<Muscle>> fetchMuscles({bool refresh = false}) {
    final inFlight = _musclesRequest;
    if (inFlight != null) {
      return inFlight;
    }

    final cached = _muscles;
    if (!refresh && cached != null) {
      return Future<List<Muscle>>.value(cached);
    }

    final request = _remote.fetchMuscles().then((value) {
      final result = List<Muscle>.unmodifiable(value);
      _muscles = result;
      return result;
    }).whenComplete(() {
      _musclesRequest = null;
    });

    _musclesRequest = request;
    return request;
  }

  Future<MuscleDetail> fetchMuscle(String slug, {bool refresh = false}) {
    final inFlight = _detailRequests[slug];
    if (inFlight != null) {
      return inFlight;
    }

    final cached = _details[slug];
    if (!refresh && cached != null) {
      return Future<MuscleDetail>.value(cached);
    }

    final request = _remote.fetchMuscle(slug).then((value) {
      _details[slug] = value;
      return value;
    }).whenComplete(() {
      _detailRequests.remove(slug);
    });

    _detailRequests[slug] = request;
    return request;
  }
}
