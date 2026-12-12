import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/data/models/movement_summary.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/data/models/muscle.dart';
import 'package:siworkout_mobile/data/models/muscle_detail.dart';
import 'package:siworkout_mobile/features/muscles/controllers/movement_list_controller.dart';

import '../../support/catalog_test_data.dart';
import '../../support/fake_muscle_remote_provider.dart';

void main() {
  test('default filter Gym dan hanya menampilkan gerakan gym', () async {
    final harness = CatalogTestHarness();
    final controller = MovementListController(
      repository: harness.muscleRepository,
      slug: 'dada',
    );

    await controller.load();

    expect(controller.filter.value, MovementType.gym);
    expect(controller.muscleName, 'Dada');
    expect(
      controller.filteredMovements.map((movement) => movement.title),
      <String>['Barbell Bench Press', 'Cable Fly'],
    );
  });

  test('filter Home menampilkan gerakan home', () async {
    final harness = CatalogTestHarness();
    final controller = MovementListController(
      repository: harness.muscleRepository,
      slug: 'dada',
    );

    await controller.load();
    controller.setFilter(MovementType.home);

    expect(
      controller.filteredMovements.map((movement) => movement.title),
      <String>['Push Up'],
    );
  });

  test('filter tanpa hasil menghasilkan daftar kosong', () async {
    final harness = CatalogTestHarness();
    final controller = MovementListController(
      repository: harness.muscleRepository,
      slug: 'leher',
    );

    await controller.load();
    controller.setFilter(MovementType.home);

    expect(controller.filteredMovements, isEmpty);
  });

  test('tipe unknown tidak masuk filter Gym maupun Home', () async {
    const detail = MuscleDetail(
      muscle: Muscle(id: 9, name: 'Leher', slug: 'leher'),
      workouts: <MovementSummary>[
        MovementSummary(
          id: 90,
          title: 'Gerakan Baru',
          slug: 'gerakan-baru',
          type: MovementType.unknown,
        ),
      ],
    );
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        muscles: sampleMuscles,
        details: <String, MuscleDetail>{'leher': detail},
      ),
    );
    final controller = MovementListController(
      repository: harness.muscleRepository,
      slug: 'leher',
    );

    await controller.load();

    expect(controller.filteredMovements, isEmpty);
    controller.setFilter(MovementType.home);
    expect(controller.filteredMovements, isEmpty);
  });

  test('slug kosong menjadi invalidResponse tanpa request', () async {
    final harness = CatalogTestHarness();
    final controller = MovementListController(
      repository: harness.muscleRepository,
      slug: '   ',
    );

    await controller.load();

    expect(controller.error.value?.kind, ErrorKind.invalidResponse);
    expect(harness.muscleProvider.detailCalls, isEmpty);
  });

  test('kegagalan detail gerakan disimpan dan dapat di-retry', () async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        muscles: sampleMuscles,
        details: sampleDetails,
        detailError: const AppException(kind: ErrorKind.server),
      ),
    );
    final controller = MovementListController(
      repository: harness.muscleRepository,
      slug: 'dada',
    );

    await controller.load();
    expect(controller.error.value?.kind, ErrorKind.server);

    harness.muscleProvider.detailError = null;
    await controller.load(refresh: true);

    expect(controller.error.value, isNull);
    expect(controller.filteredMovements, hasLength(2));
  });
}
