import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/features/home/controllers/home_controller.dart';

import '../../support/catalog_test_data.dart';
import '../../support/fake_muscle_remote_provider.dart';
import '../../support/fake_schedule_remote_provider.dart';

void main() {
  test('load sukses mengisi statistik dan menghentikan loading', () async {
    final harness = CatalogTestHarness();
    final controller = HomeController(repository: harness.catalogRepository);

    expect(controller.isLoading.value, isTrue);

    await controller.load();

    expect(controller.isLoading.value, isFalse);
    expect(controller.error.value, isNull);
    expect(controller.stats.value?.totalMovements, 7);
    expect(controller.stats.value?.totalMuscles, 4);
    expect(controller.stats.value?.totalSchedules, 2);
  });

  test('load gagal menyimpan error tanpa statistik', () async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        muscles: sampleMuscles,
        detailError: const AppException(kind: ErrorKind.timeout),
      ),
    );
    final controller = HomeController(repository: harness.catalogRepository);

    await controller.load();

    expect(controller.isLoading.value, isFalse);
    expect(controller.stats.value, isNull);
    expect(controller.error.value?.kind, ErrorKind.timeout);
  });

  test('retry setelah gagal memuat statistik', () async {
    final harness = CatalogTestHarness(
      scheduleProvider: FakeScheduleRemoteProvider(
        schedules: sampleSchedules,
        error: const AppException(kind: ErrorKind.server),
      ),
    );
    final controller = HomeController(repository: harness.catalogRepository);

    await controller.load();
    expect(controller.error.value?.kind, ErrorKind.server);

    harness.scheduleProvider.error = null;
    await controller.load(refresh: true);

    expect(controller.error.value, isNull);
    expect(controller.stats.value?.totalSchedules, 2);
  });
}
