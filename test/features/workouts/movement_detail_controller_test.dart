import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/features/workouts/controllers/movement_detail_controller.dart';

import '../../support/fake_muscle_remote_provider.dart';
import '../../support/workout_test_data.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  MovementDetailController build(
    WorkoutTestHarness harness, {
    String slug = 'barbell-bench-press',
    MovementType filter = MovementType.gym,
  }) {
    return MovementDetailController(
      workoutRepository: harness.workoutRepository,
      muscleRepository: harness.muscleRepository,
      slug: slug,
      filter: filter,
    );
  }

  test('memuat detail dan sibling sesuai filter Gym', () async {
    final harness = WorkoutTestHarness();
    final controller = build(harness);

    await controller.load();
    // Sibling dimuat tanpa menunggu; beri kesempatan future selesai.
    await Future<void>.delayed(Duration.zero);

    expect(controller.detail.value?.title, 'Barbell Bench Press');
    expect(controller.error.value, isNull);
    expect(controller.isLoading.value, isFalse);
    expect(controller.activeFilter, MovementType.gym);
    expect(
      controller.siblings.value?.map((movement) => movement.slug).toList(),
      <String>['barbell-bench-press', 'cable-fly'],
    );
    expect(controller.previous, isNull);
    expect(controller.next?.slug, 'cable-fly');
  });

  test('filter Home hanya menampilkan gerakan home', () async {
    final harness = WorkoutTestHarness();
    final controller = build(
      harness,
      slug: 'push-up',
      filter: MovementType.home,
    );

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(
      controller.siblings.value?.map((movement) => movement.slug).toList(),
      <String>['push-up'],
    );
    expect(controller.previous, isNull);
    expect(controller.next, isNull);
  });

  test('tanpa filter memakai seluruh gerakan otot', () async {
    final harness = WorkoutTestHarness();
    final controller = build(
      harness,
      slug: 'push-up',
      filter: MovementType.unknown,
    );

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(controller.activeFilter, isNull);
    expect(controller.siblings.value, hasLength(3));
    expect(controller.previous?.slug, 'barbell-bench-press');
    expect(controller.next?.slug, 'cable-fly');
  });

  test('filter tidak cocok fallback ke seluruh gerakan otot', () async {
    final harness = WorkoutTestHarness();
    final controller = build(
      harness,
      slug: 'push-up',
      filter: MovementType.gym,
    );

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(controller.siblings.value, hasLength(3));
    expect(controller.previous?.slug, 'barbell-bench-press');
  });

  test('batas list menonaktifkan previous dan next', () async {
    final harness = WorkoutTestHarness();
    final controller = build(
      harness,
      slug: 'cable-fly',
      filter: MovementType.gym,
    );

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(controller.previous?.slug, 'barbell-bench-press');
    expect(controller.next, isNull);
  });

  test('404 menghasilkan error notFound', () async {
    final harness = WorkoutTestHarness();
    final controller = build(harness, slug: 'tidak-ada');

    await controller.load();

    expect(controller.error.value?.kind, ErrorKind.notFound);
    expect(controller.detail.value, isNull);
    expect(controller.isLoading.value, isFalse);
  });

  test('retry memuat ulang dan memulihkan detail', () async {
    final harness = WorkoutTestHarness();
    harness.workoutProvider.error = const AppException(
      kind: ErrorKind.network,
    );
    final controller = build(harness);

    await controller.load();
    expect(controller.error.value?.kind, ErrorKind.network);

    harness.workoutProvider.error = null;
    await controller.retry();
    await Future<void>.delayed(Duration.zero);

    expect(controller.error.value, isNull);
    expect(controller.detail.value?.slug, 'barbell-bench-press');
    expect(harness.workoutProvider.calls, hasLength(2));
  });

  test('slug kosong tidak memanggil remote', () async {
    final harness = WorkoutTestHarness();
    final controller = build(harness, slug: '   ');

    await controller.load();

    expect(controller.error.value?.kind, ErrorKind.invalidResponse);
    expect(harness.workoutProvider.calls, isEmpty);
  });

  test('kegagalan sibling tidak menggagalkan detail utama', () async {
    final harness = WorkoutTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        detailError: const AppException(kind: ErrorKind.server),
      ),
    );
    final controller = build(harness);

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(controller.detail.value?.slug, 'barbell-bench-press');
    expect(controller.error.value, isNull);
    expect(controller.siblings.value, isNull);
    expect(controller.hasSiblings, isFalse);
    expect(controller.next, isNull);
    expect(controller.isSiblingsLoading.value, isFalse);
  });

  test('detail tanpa muscle group tidak memuat sibling', () async {
    final harness = WorkoutTestHarness();
    final controller = build(harness, slug: 'tanpa-otot');

    await controller.load();
    await Future<void>.delayed(Duration.zero);

    expect(controller.detail.value?.muscleGroup, isNull);
    expect(controller.siblings.value, isNull);
    expect(harness.muscleProvider.detailCalls, isEmpty);
  });

  test('detail dari cache langsung tersedia sebelum request selesai', () async {
    final harness = WorkoutTestHarness();
    await harness.workoutRepository.fetchWorkout('barbell-bench-press');

    final controller = build(harness);

    expect(controller.detail.value?.slug, 'barbell-bench-press');

    await controller.load();
    expect(harness.workoutProvider.calls, hasLength(1));
  });

  test('unknown tipe filter tidak dianggap filter aktif', () async {
    final harness = WorkoutTestHarness();
    final controller = build(
      harness,
      filter: MovementType.unknown,
    );

    expect(controller.activeFilter, isNull);
  });
}
