import '../../core/network/api_client.dart';
import '../models/schedule_summary.dart';
import 'json_decoding.dart';

/// Akses remote daftar template jadwal.
///
/// Sprint 3 hanya memakai jumlah template untuk statistik Beranda.
class ScheduleRemoteProvider {
  ScheduleRemoteProvider(this._client);

  final ApiClient _client;

  Future<List<ScheduleSummary>> fetchSchedules() async {
    final response = await _client.request<List<ScheduleSummary>>(
      '/schedules',
      decode: (data) => decodeList(data, ScheduleSummary.fromJson),
    );
    return response.data;
  }
}
