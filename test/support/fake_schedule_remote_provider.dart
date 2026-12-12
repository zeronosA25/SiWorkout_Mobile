import 'package:siworkout_mobile/data/models/schedule_summary.dart';
import 'package:siworkout_mobile/data/providers/schedule_remote_provider.dart';

/// Provider jadwal palsu untuk unit dan widget test.
class FakeScheduleRemoteProvider implements ScheduleRemoteProvider {
  FakeScheduleRemoteProvider({
    this.schedules = const <ScheduleSummary>[],
    this.error,
    this.onFetchSchedules,
  });

  List<ScheduleSummary> schedules;
  Object? error;
  Future<List<ScheduleSummary>> Function()? onFetchSchedules;

  int calls = 0;

  @override
  Future<List<ScheduleSummary>> fetchSchedules() async {
    calls++;
    final handler = onFetchSchedules;
    if (handler != null) {
      return handler();
    }
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return schedules;
  }
}
