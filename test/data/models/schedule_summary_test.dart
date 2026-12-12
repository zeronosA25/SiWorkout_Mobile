import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/data/models/schedule_summary.dart';

void main() {
  test('ScheduleSummary mem-parse field /api/schedules aktual', () {
    final schedule = ScheduleSummary.fromJson(<String, dynamic>{
      'id': 1,
      'nama_template': 'Full Body 3 Hari',
      'slug': 'full-body-3-hari',
      'deskripsi': 'Template pemula',
      'jumlah_hari_per_minggu': 3,
    });

    expect(schedule.id, 1);
    expect(schedule.name, 'Full Body 3 Hari');
    expect(schedule.slug, 'full-body-3-hari');
    expect(schedule.description, 'Template pemula');
    expect(schedule.daysPerWeek, 3);
  });

  test('field wajib yang hilang melempar FormatException', () {
    expect(
      () => ScheduleSummary.fromJson(<String, dynamic>{
        'id': 1,
        'slug': 'full-body',
      }),
      throwsFormatException,
    );
  });
}
