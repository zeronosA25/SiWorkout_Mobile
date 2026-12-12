import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/config/app_config.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/network/api_client.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';
import 'package:siworkout_mobile/data/providers/schedule_remote_provider.dart';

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
  test('fetchSchedules memakai path /schedules dan field aktual', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'nama_template': 'Full Body 3 Hari',
            'slug': 'full-body-3-hari',
            'deskripsi': null,
            'jumlah_hari_per_minggu': 3,
          },
        ],
      }),
    );

    final result =
        await ScheduleRemoteProvider(_buildClient(adapter)).fetchSchedules();

    expect(adapter.lastRequest?.path, '/schedules');
    expect(result.single.name, 'Full Body 3 Hari');
    expect(result.single.daysPerWeek, 3);
  });

  test('data jadwal rusak menjadi invalidResponse', () async {
    final adapter = FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'success': true,
        'data': <Map<String, dynamic>>[
          <String, dynamic>{'id': 1},
        ],
      }),
    );

    expect(
      () => ScheduleRemoteProvider(_buildClient(adapter)).fetchSchedules(),
      throwsA(
        isA<AppException>().having(
          (error) => error.kind,
          'kind',
          ErrorKind.invalidResponse,
        ),
      ),
    );
  });
}
