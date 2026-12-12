import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/config/app_config.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/network/api_client.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';
import 'package:siworkout_mobile/data/providers/muscle_remote_provider.dart';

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

void main() {
  test('fetchMuscles memakai path /muscles dan envelope success', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'name': 'Dada',
            'slug': 'dada',
            'description': null,
          },
        ],
      }),
    );

    final result =
        await MuscleRemoteProvider(_buildClient(adapter)).fetchMuscles();

    expect(adapter.lastRequest?.path, '/muscles');
    expect(result, hasLength(1));
    expect(result.single.name, 'Dada');
  });

  test('fetchMuscle memakai path /muscles/{slug} dan key workouts', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'id': 1,
          'name': 'Dada',
          'slug': 'dada',
          'description': null,
          'workouts': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 10,
              'title': 'Push Up',
              'slug': 'push-up',
              'type': 'home',
              'description': null,
              'image': 'workouts/push-up.jpg',
            },
          ],
        },
      }),
    );

    final result =
        await MuscleRemoteProvider(_buildClient(adapter)).fetchMuscle('dada');

    expect(adapter.lastRequest?.path, '/muscles/dada');
    expect(result.name, 'Dada');
    expect(result.workouts.single.title, 'Push Up');
    expect(result.workouts.single.imageUrl, isNull);
  });

  test('respons sukses dengan data rusak menjadi invalidResponse', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': <Map<String, dynamic>>[
          <String, dynamic>{'name': 'Dada'},
        ],
      }),
    );

    expect(
      () => MuscleRemoteProvider(_buildClient(adapter)).fetchMuscles(),
      throwsA(
        isA<AppException>().having(
          (error) => error.kind,
          'kind',
          ErrorKind.invalidResponse,
        ),
      ),
    );
  });

  test('404 otot dipetakan menjadi notFound', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(
        <String, dynamic>{
          'success': false,
          'message': 'Bagian otot tidak ditemukan.',
        },
        statusCode: 404,
      ),
    );

    expect(
      () =>
          MuscleRemoteProvider(_buildClient(adapter)).fetchMuscle('tidak-ada'),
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
