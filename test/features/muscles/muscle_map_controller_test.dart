import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/features/muscles/controllers/muscle_map_controller.dart';

import '../../support/catalog_test_data.dart';
import '../../support/fake_muscle_remote_provider.dart';

void main() {
  test('load mengisi otot dan memilih otot pertama', () async {
    final harness = CatalogTestHarness();
    final controller = MuscleMapController(
      repository: harness.muscleRepository,
    );

    await controller.load();

    expect(controller.isLoading.value, isFalse);
    expect(controller.muscles, hasLength(4));
    expect(controller.selectedSlug.value, 'bahu');
    expect(controller.selectedMuscle?.name, 'Bahu');
  });

  test('pemilihan otot diperbarui dan dipertahankan saat reload', () async {
    final harness = CatalogTestHarness();
    final controller = MuscleMapController(
      repository: harness.muscleRepository,
    );

    await controller.load();
    final dada =
        controller.muscles.firstWhere((muscle) => muscle.slug == 'dada');
    controller.selectMuscle(dada);

    expect(controller.selectedSlug.value, 'dada');

    await controller.load(refresh: true);
    expect(controller.selectedSlug.value, 'dada');
  });

  test('daftar otot kosong tidak memilih apa pun', () async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(),
    );
    final controller = MuscleMapController(
      repository: harness.muscleRepository,
    );

    await controller.load();

    expect(controller.muscles, isEmpty);
    expect(controller.selectedSlug.value, isNull);
    expect(controller.selectedMuscle, isNull);
  });

  test('kegagalan memuat otot disimpan sebagai error', () async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        musclesError: const AppException(kind: ErrorKind.network),
      ),
    );
    final controller = MuscleMapController(
      repository: harness.muscleRepository,
    );

    await controller.load();

    expect(controller.error.value?.kind, ErrorKind.network);
    expect(controller.isLoading.value, isFalse);
  });
}
