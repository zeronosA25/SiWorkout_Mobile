import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/network/envelope_adapter.dart';

void main() {
  const adapter = EnvelopeAdapter();

  Map<String, dynamic> decodeMap(Object? data) {
    return (data! as Map).cast<String, dynamic>();
  }

  test('membaca envelope target {data, meta, message}', () {
    final result = adapter.adapt<Map<String, dynamic>>(
      <String, dynamic>{
        'data': <String, dynamic>{'id': 1},
        'meta': <String, dynamic>{'page': 1, 'per_page': 20},
        'message': 'OK',
      },
      decode: decodeMap,
    );

    expect(result.data['id'], 1);
    expect(result.meta?['page'], 1);
    expect(result.message, 'OK');
  });

  test('membaca envelope lama {success, data}', () {
    final result = adapter.adapt<Map<String, dynamic>>(
      <String, dynamic>{
        'success': true,
        'data': <String, dynamic>{'id': 2},
      },
      decode: decodeMap,
    );

    expect(result.data['id'], 2);
    expect(result.meta, isNull);
  });

  test('success=false dipetakan menjadi error', () {
    expect(
      () => adapter.adapt<Object?>(
        <String, dynamic>{'success': false, 'message': 'Gagal'},
        decode: (data) => data,
      ),
      throwsA(
        isA<AppException>()
            .having((e) => e.kind, 'kind', ErrorKind.invalidResponse)
            .having((e) => e.serverMessage, 'serverMessage', 'Gagal'),
      ),
    );
  });

  test('body tanpa data dianggap respons tidak valid', () {
    expect(
      () => adapter.adapt<Object?>(
        <String, dynamic>{'message': 'OK'},
        decode: (data) => data,
      ),
      throwsA(
        isA<AppException>().having(
          (e) => e.kind,
          'kind',
          ErrorKind.invalidResponse,
        ),
      ),
    );
  });

  test('body bukan objek dianggap respons tidak valid', () {
    expect(
      () => adapter.adapt<Object?>('bukan json', decode: (data) => data),
      throwsA(
        isA<AppException>().having(
          (e) => e.kind,
          'kind',
          ErrorKind.invalidResponse,
        ),
      ),
    );
  });

  test('decode menerima data berbentuk list', () {
    final result = adapter.adapt<List<Object?>>(
      <String, dynamic>{
        'success': true,
        'data': <Object?>[
          <String, dynamic>{'id': 1},
        ],
      },
      decode: (data) => (data! as List).cast<Object?>(),
    );

    expect(result.data, hasLength(1));
  });
}
