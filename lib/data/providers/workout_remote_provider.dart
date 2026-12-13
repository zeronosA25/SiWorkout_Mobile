import '../../core/network/api_client.dart';
import '../models/workout_detail.dart';
import 'json_decoding.dart';

/// Akses remote detail gerakan.
class WorkoutRemoteProvider {
  WorkoutRemoteProvider(this._client);

  final ApiClient _client;

  Future<WorkoutDetail> fetchWorkout(String slug) async {
    final response = await _client.request<WorkoutDetail>(
      '/workouts/${Uri.encodeComponent(slug)}',
      decode: (data) => decodeObject(data, WorkoutDetail.fromJson),
    );
    return response.data;
  }
}
