import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/data/models/movement_summary.dart';
import 'package:siworkout_mobile/data/models/muscle.dart';
import 'package:siworkout_mobile/data/models/muscle_detail.dart';
import 'package:siworkout_mobile/data/repositories/catalog_repository.dart';
import 'package:siworkout_mobile/data/repositories/muscle_repository.dart';

import '../../support/catalog_test_data.dart';
import '../../support/fake_muscle_remote_provider.dart';
import '../../support/fake_schedule_remote_provider.dart';

void main() {
  test('statistik mengikuti jumlah otot aktual, bukan asumsi enam', () async {
    final harness = CatalogTestHarness();
    final stats = await harness.catalogRepository.loadStats();

    expect(stats.totalMuscles, 4);
    expect(stats.totalMovements, 7);
    expect(stats.totalSchedules, 2);
    expect(harness.muscleProvider.musclesCalls, 1);
    expect(harness.muscleProvider.detailCalls, hasLength(4));
    expect(harness.scheduleProvider.calls, 1);
  });

  test('statistik sama dengan jumlah workouts yang dikembalikan API', () async {
    final harness = CatalogTestHarness();
    final expected = sampleDetails.values.fold<int>(
      0,
      (total, detail) => total + detail.workouts.length,
    );

    final stats = await harness.catalogRepository.loadStats();

    expect(stats.totalMovements, expected);
  });

  test('hasil statistik di-cache selama sesi', () async {
    final harness = CatalogTestHarness();

    final first = await harness.catalogRepository.loadStats();
    final second = await harness.catalogRepository.loadStats();

    expect(second.totalMovements, first.totalMovements);
    expect(harness.muscleProvider.musclesCalls, 1);
    expect(harness.muscleProvider.detailCalls, hasLength(4));
    expect(harness.scheduleProvider.calls, 1);
  });

  test('refresh memuat ulang daftar dan seluruh detail otot', () async {
    final harness = CatalogTestHarness();

    await harness.catalogRepository.loadStats();
    await harness.catalogRepository.loadStats(refresh: true);

    expect(harness.muscleProvider.musclesCalls, 2);
    expect(harness.muscleProvider.detailCalls, hasLength(8));
    expect(harness.scheduleProvider.calls, 2);
  });

  test('daftar otot kosong menghasilkan statistik nol tanpa detail', () async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(),
    );

    final stats = await harness.catalogRepository.loadStats();

    expect(stats.totalMuscles, 0);
    expect(stats.totalMovements, 0);
    expect(stats.totalSchedules, 2);
    expect(harness.muscleProvider.detailCalls, isEmpty);
  });

  test('kegagalan detail otot diteruskan sebagai AppException', () async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        muscles: sampleMuscles,
        detailError: const AppException(kind: ErrorKind.timeout),
      ),
    );

    await expectLater(
      harness.catalogRepository.loadStats(),
      throwsA(
        isA<AppException>().having(
          (error) => error.kind,
          'kind',
          ErrorKind.timeout,
        ),
      ),
    );
  });

  test('dua otot dengan jumlah gerakan berbeda dihitung benar', () async {
    final muscles = <Muscle>[
      const Muscle(id: 1, name: 'Dada', slug: 'dada'),
      const Muscle(id: 2, name: 'Bahu', slug: 'bahu'),
    ];
    final details = <String, MuscleDetail>{
      'dada': sampleDetails['dada']!,
      'bahu': const MuscleDetail(
        muscle: Muscle(id: 2, name: 'Bahu', slug: 'bahu'),
        workouts: <MovementSummary>[],
      ),
    };
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        muscles: muscles,
        details: details,
      ),
      scheduleProvider: FakeScheduleRemoteProvider(),
    );

    final stats = await harness.catalogRepository.loadStats();

    expect(stats.totalMuscles, 2);
    expect(stats.totalMovements, 3);
    expect(stats.totalSchedules, 0);
    expect(harness.muscleProvider.detailCalls, hasLength(2));
  });

  test('repository memakai MuscleRepository yang sama (cache bersama)',
      () async {
    final provider = FakeMuscleRemoteProvider(
      muscles: sampleMuscles,
      details: sampleDetails,
    );
    final muscleRepository = MuscleRepository(remote: provider);
    final catalogRepository = CatalogRepository(
      muscleRepository: muscleRepository,
      scheduleRemoteProvider:
          FakeScheduleRemoteProvider(schedules: sampleSchedules),
    );

    await catalogRepository.loadStats();
    await muscleRepository.fetchMuscles();
    await muscleRepository.fetchMuscle('dada');

    expect(provider.musclesCalls, 1);
    expect(provider.detailCalls, hasLength(4));
  });
}
