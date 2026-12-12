import '../../core/network/api_client.dart';
import '../models/muscle.dart';
import '../models/muscle_detail.dart';
import 'json_decoding.dart';

/// Akses remote katalog otot dan gerakan.
class MuscleRemoteProvider {
  MuscleRemoteProvider(this._client);

  final ApiClient _client;

  Future<List<Muscle>> fetchMuscles() async {
    final response = await _client.request<List<Muscle>>(
      '/muscles',
      decode: (data) => decodeList(data, Muscle.fromJson),
    );
    return response.data;
  }

  Future<MuscleDetail> fetchMuscle(String slug) async {
    final response = await _client.request<MuscleDetail>(
      '/muscles/${Uri.encodeComponent(slug)}',
      decode: (data) => decodeObject(data, MuscleDetail.fromJson),
    );
    return response.data;
  }
}
