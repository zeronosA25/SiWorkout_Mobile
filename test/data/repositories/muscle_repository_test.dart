import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/data/models/muscle.dart';
import 'package:siworkout_mobile/data/models/muscle_detail.dart';
import 'package:siworkout_mobile/data/repositories/muscle_repository.dart';

import '../../support/catalog_test_data.dart';
import '../../support/fake_muscle_remote_provider.dart';

void main() {
  test('daftar otot di-cache selama sesi', () async {
    final provider = FakeMuscleRemoteProvider(muscles: sampleMuscles);
    final repository = MuscleRepository(remote: provider);

    final first = await repository.fetchMuscles();
    final second = await repository.fetchMuscles();

    expect(first, hasLength(4));
    expect(second, same(first));
    expect(provider.musclesCalls, 1);
  });

  test('request daftar otot yang berjalan dideduplikasi', () async {
    final completer = Completer<List<Muscle>>();
    final provider = FakeMuscleRemoteProvider(
      onFetchMuscles: () => completer.future,
    );
    final repository = MuscleRepository(remote: provider);

    final first = repository.fetchMuscles();
    final second = repository.fetchMuscles();

    expect(provider.musclesCalls, 1);

    completer.complete(sampleMuscles);
    await Future.wait(<Future<List<Muscle>>>[first, second]);
  });

  test('refresh memaksa request daftar otot baru', () async {
    final provider = FakeMuscleRemoteProvider(muscles: sampleMuscles);
    final repository = MuscleRepository(remote: provider);

    await repository.fetchMuscles();
    await repository.fetchMuscles(refresh: true);

    expect(provider.musclesCalls, 2);
  });

  test('detail otot di-cache dan request berjalan dideduplikasi', () async {
    final completer = Completer<MuscleDetail>();
    final provider = FakeMuscleRemoteProvider(
      onFetchMuscle: (slug) => completer.future,
    );
    final repository = MuscleRepository(remote: provider);

    final first = repository.fetchMuscle('dada');
    final second = repository.fetchMuscle('dada');

    expect(provider.detailCalls, <String>['dada']);

    completer.complete(sampleDetails['dada']!);
    final result = await first;
    await second;

    expect(result.name, 'Dada');
    expect(provider.detailCalls, <String>['dada']);

    await repository.fetchMuscle('dada');
    expect(provider.detailCalls, <String>['dada']);
  });

  test('kegagalan tidak disimpan sebagai cache', () async {
    final provider = FakeMuscleRemoteProvider(
      musclesError: const AppException(kind: ErrorKind.network),
    );
    final repository = MuscleRepository(remote: provider);

    await expectLater(
      repository.fetchMuscles(),
      throwsA(isA<AppException>()),
    );

    provider.musclesError = null;
    provider.muscles = sampleMuscles;

    final result = await repository.fetchMuscles();
    expect(result, hasLength(4));
    expect(provider.musclesCalls, 2);
  });
}
