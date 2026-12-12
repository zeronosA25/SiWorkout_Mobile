import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/config/app_config.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/network/api_client.dart';
import 'package:siworkout_mobile/core/network/auth_interceptor.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';

import '../../support/fake_secure_key_value_store.dart';

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Object? data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

Map<String, dynamic> _decodeMap(Object? data) {
  return (data! as Map).cast<String, dynamic>();
}

void main() {
  late FakeSecureKeyValueStore store;
  late TokenStorage tokenStorage;

  setUp(() {
    store = FakeSecureKeyValueStore();
    tokenStorage = TokenStorage(store);
  });

  ApiClient buildClient({
    required _FakeHttpClientAdapter adapter,
    Future<void> Function()? onUnauthorized,
  }) {
    final client = ApiClient(
      config: const AppConfig(),
      tokenStorage: tokenStorage,
      onUnauthorized: onUnauthorized,
      enableLogging: false,
    );
    client.dio.httpClientAdapter = adapter;
    return client;
  }

  test('menambahkan header Authorization saat token tersedia', () async {
    await tokenStorage.saveToken('token-rahasia');
    final adapter = _FakeHttpClientAdapter(
      (_) => _jsonBody(
          <String, dynamic>{'success': true, 'data': <String, dynamic>{}}),
    );

    await buildClient(
      adapter: adapter,
    ).request<Map<String, dynamic>>('/profil', decode: _decodeMap);

    expect(
        adapter.lastRequest?.headers['Authorization'], 'Bearer token-rahasia');
  });

  test('tidak menambahkan header saat token tidak ada', () async {
    final adapter = _FakeHttpClientAdapter(
      (_) => _jsonBody(
          <String, dynamic>{'success': true, 'data': <String, dynamic>{}}),
    );

    await buildClient(
      adapter: adapter,
    ).request<Map<String, dynamic>>('/muscles', decode: _decodeMap);

    expect(adapter.lastRequest?.headers.containsKey('Authorization'), isFalse);
  });

  test('skipAuth tidak mengirim token', () async {
    await tokenStorage.saveToken('token-rahasia');
    final adapter = _FakeHttpClientAdapter(
      (_) => _jsonBody(
          <String, dynamic>{'success': true, 'data': <String, dynamic>{}}),
    );

    await buildClient(adapter: adapter).request<Map<String, dynamic>>(
      '/login',
      method: 'POST',
      decode: _decodeMap,
      extra: <String, Object?>{AuthInterceptor.skipAuthKey: true},
    );

    expect(adapter.lastRequest?.headers.containsKey('Authorization'), isFalse);
  });

  test('respons sukses dinormalisasi menjadi ApiResponse', () async {
    final adapter = _FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'data': <String, dynamic>{'id': 7},
        'meta': <String, dynamic>{'page': 1},
        'message': 'OK',
      }),
    );

    final response = await buildClient(
      adapter: adapter,
    ).request<Map<String, dynamic>>('/muscles', decode: _decodeMap);

    expect(response.data['id'], 7);
    expect(response.meta?['page'], 1);
    expect(response.message, 'OK');
  });

  test('status 422 menjadi AppException.validation', () async {
    final adapter = _FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{
        'message': 'The given data was invalid.',
        'errors': <String, dynamic>{
          'email': <String>['Email wajib diisi.'],
        },
      }, statusCode: 422),
    );

    await expectLater(
      buildClient(
        adapter: adapter,
      ).request<Map<String, dynamic>>('/login',
          method: 'POST', decode: _decodeMap),
      throwsA(
        isA<AppException>()
            .having((e) => e.kind, 'kind', ErrorKind.validation)
            .having(
                (e) => e.fieldErrors['email'], 'fieldErrors.email', <String>[
          'Email wajib diisi.',
        ]),
      ),
    );
  });

  test('status 401 menghapus token dan memanggil onUnauthorized sekali',
      () async {
    await tokenStorage.saveToken('token-lama');
    var unauthorizedCalls = 0;
    final adapter = _FakeHttpClientAdapter(
      (_) => _jsonBody(<String, dynamic>{'message': 'Unauthenticated.'},
          statusCode: 401),
    );

    await expectLater(
      buildClient(
        adapter: adapter,
        onUnauthorized: () async => unauthorizedCalls++,
      ).request<Map<String, dynamic>>('/profil', decode: _decodeMap),
      throwsA(
        isA<AppException>().having(
          (e) => e.kind,
          'kind',
          ErrorKind.unauthorized,
        ),
      ),
    );

    expect(unauthorizedCalls, 1);
    expect(store.values, isEmpty);
  });
}
