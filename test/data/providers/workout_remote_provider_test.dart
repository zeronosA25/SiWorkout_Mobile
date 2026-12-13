import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/config/app_config.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/network/api_client.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/data/providers/workout_remote_provider.dart';

import '../../support/fake_http_client_adapter.dart';
import '../../support/fake_secure_key_value_store.dart';

ResponseBody _jsonBody(Object? data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

ApiClient _buildClient(FakeHttpClientAdapter adapter) {
  final client = ApiClient(
    config: const AppConfig(),
    tokenStorage: TokenStorage(FakeSecureKeyValueStore()),
    enableLogging: false,
  );
  client.dio.httpClientAdapter = adapter;
  return client;
}

Map<String, dynamic> _detailPayload({String slug = 'push-up'}) {
  return <String, dynamic>{
    'id': 2,
    'title': 'Push Up',
    'slug': slug,
    'type': 'home',
    'description': 'Latihan tubuh bagian atas.',
    'guide': '<p>Posisi plank</p>',
    'common_mistakes': '<ul><li><strong>❌ Pinggul turun</strong></li></ul>',
    'video_url': 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    'video_id': 'dQw4w9WgXcQ',
    'image': 'https://example.com/push-up.jpg',
    'muscle_group': <String, dynamic>{
      'id': 2,
      'name': 'Dada',
      'slug': 'dada',
      'description': null,
    },
    'equipments': <dynamic>[],
  };
}

void main() {
  test('fetchWorkout memakai path /workouts/{slug}', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': _detailPayload(),
      }),
    );

    final result =
        await WorkoutRemoteProvider(_buildClient(adapter)).fetchWorkout(
      'push-up',
    );

    expect(adapter.lastRequest?.path, '/workouts/push-up');
    expect(result.title, 'Push Up');
    expect(result.type, MovementType.home);
    expect(result.videoId, 'dQw4w9WgXcQ');
    expect(result.muscleGroup?.slug, 'dada');
  });

  test('slug dengan karakter khusus di-encode', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': _detailPayload(slug: 'gerakan aneh'),
      }),
    );

    await WorkoutRemoteProvider(_buildClient(adapter)).fetchWorkout(
      'gerakan aneh',
    );

    expect(adapter.lastRequest?.path, '/workouts/gerakan%20aneh');
  });

  test('data rusak menjadi invalidResponse', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{'title': 'Tanpa id'},
      }),
    );

    expect(
      () =>
          WorkoutRemoteProvider(_buildClient(adapter)).fetchWorkout('push-up'),
      throwsA(
        isA<AppException>().having(
          (error) => error.kind,
          'kind',
          ErrorKind.invalidResponse,
        ),
      ),
    );
  });

  test('404 dipetakan menjadi notFound', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(
        <String, dynamic>{
          'success': false,
          'message': 'Workout tidak ditemukan.',
        },
        statusCode: 404,
      ),
    );

    expect(
      () => WorkoutRemoteProvider(_buildClient(adapter)).fetchWorkout('hilang'),
      throwsA(
        isA<AppException>().having(
          (error) => error.kind,
          'kind',
          ErrorKind.notFound,
        ),
      ),
    );
  });
}
