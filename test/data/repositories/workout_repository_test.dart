import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/data/models/workout_detail.dart';
import 'package:siworkout_mobile/data/repositories/workout_repository.dart';

import '../../support/fake_workout_remote_provider.dart';

WorkoutDetail _detail(String slug, {String title = 'Push Up'}) {
  return WorkoutDetail(
    id: 1,
    title: title,
    slug: slug,
    type: MovementType.home,
  );
}

void main() {
  test('fetchWorkout mengambil dari remote pada panggilan pertama', () async {
    final provider = FakeWorkoutRemoteProvider(
      details: <String, WorkoutDetail>{'push-up': _detail('push-up')},
    );
    final repository = WorkoutRepository(remote: provider);

    final result = await repository.fetchWorkout('push-up');

    expect(result.slug, 'push-up');
    expect(provider.calls, <String>['push-up']);
  });

  test('panggilan kedua memakai cache tanpa request tambahan', () async {
    final provider = FakeWorkoutRemoteProvider(
      details: <String, WorkoutDetail>{'push-up': _detail('push-up')},
    );
    final repository = WorkoutRepository(remote: provider);

    await repository.fetchWorkout('push-up');
    await repository.fetchWorkout('push-up');

    expect(provider.calls, <String>['push-up']);
  });

  test('refresh memaksa request baru', () async {
    final provider = FakeWorkoutRemoteProvider(
      details: <String, WorkoutDetail>{'push-up': _detail('push-up')},
    );
    final repository = WorkoutRepository(remote: provider);

    await repository.fetchWorkout('push-up');
    await repository.fetchWorkout('push-up', refresh: true);

    expect(provider.calls, <String>['push-up', 'push-up']);
  });

  test('request bersamaan digabung menjadi satu', () async {
    var resolve = false;
    final provider = FakeWorkoutRemoteProvider(
      onFetch: (slug) async {
        // Menunggu flag agar dua pemanggil benar-benar bersamaan.
        while (!resolve) {
          await Future<void>.delayed(Duration.zero);
        }
        return _detail(slug);
      },
    );
    final repository = WorkoutRepository(remote: provider);

    final first = repository.fetchWorkout('push-up');
    final second = repository.fetchWorkout('push-up');
    resolve = true;

    await Future.wait<WorkoutDetail>(<Future<WorkoutDetail>>[first, second]);

    expect(provider.calls, <String>['push-up']);
  });

  test('error tidak disimpan ke cache', () async {
    final provider = FakeWorkoutRemoteProvider(
      error: const AppException(kind: ErrorKind.network),
    );
    final repository = WorkoutRepository(remote: provider);

    await expectLater(
      repository.fetchWorkout('push-up'),
      throwsA(isA<AppException>()),
    );
    expect(repository.cachedWorkout('push-up'), isNull);

    provider.error = null;
    provider.details = <String, WorkoutDetail>{'push-up': _detail('push-up')};

    final result = await repository.fetchWorkout('push-up');

    expect(result.slug, 'push-up');
    expect(provider.calls, hasLength(2));
  });

  test('cachedWorkout mengembalikan nilai sinkron setelah sukses', () async {
    final provider = FakeWorkoutRemoteProvider(
      details: <String, WorkoutDetail>{'push-up': _detail('push-up')},
    );
    final repository = WorkoutRepository(remote: provider);

    expect(repository.cachedWorkout('push-up'), isNull);
    await repository.fetchWorkout('push-up');

    expect(repository.cachedWorkout('push-up')?.slug, 'push-up');
  });

  test('slug berbeda memiliki cache terpisah', () async {
    final provider = FakeWorkoutRemoteProvider(
      details: <String, WorkoutDetail>{
        'push-up': _detail('push-up', title: 'Push Up'),
        'cable-fly': _detail('cable-fly', title: 'Cable Fly'),
      },
    );
    final repository = WorkoutRepository(remote: provider);

    await repository.fetchWorkout('push-up');
    await repository.fetchWorkout('cable-fly');

    expect(repository.cachedWorkout('push-up')?.title, 'Push Up');
    expect(repository.cachedWorkout('cable-fly')?.title, 'Cable Fly');
  });
}
