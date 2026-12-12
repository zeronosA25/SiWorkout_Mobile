import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/errors/error_mapper.dart';

void main() {
  const mapper = ErrorMapper();

  DioException badResponse(int statusCode, [Object? body]) {
    final options = RequestOptions(path: '/contoh');
    return DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response<Object?>(
        requestOptions: options,
        statusCode: statusCode,
        data: body,
      ),
    );
  }

  test('status 401 menjadi unauthorized dan menandai sesi harus dihapus', () {
    final exception = mapper.map(badResponse(401));

    expect(exception.kind, ErrorKind.unauthorized);
    expect(exception.statusCode, 401);
    expect(exception.shouldClearSession, isTrue);
  });

  test('status 403 menjadi forbidden', () {
    expect(mapper.map(badResponse(403)).kind, ErrorKind.forbidden);
  });

  test('status 404 menjadi notFound', () {
    expect(mapper.map(badResponse(404)).kind, ErrorKind.notFound);
  });

  test('status 422 memetakan error per field', () {
    final exception = mapper.map(
      badResponse(422, <String, dynamic>{
        'message': 'The given data was invalid.',
        'errors': <String, dynamic>{
          'email': <String>['Email wajib diisi.'],
          'password': 'Password terlalu pendek.',
        },
      }),
    );

    expect(exception.kind, ErrorKind.validation);
    expect(exception.fieldErrors['email'], <String>['Email wajib diisi.']);
    expect(exception.fieldErrors['password'], <String>[
      'Password terlalu pendek.',
    ]);
  });

  test('status 429 menjadi rateLimit', () {
    expect(mapper.map(badResponse(429)).kind, ErrorKind.rateLimit);
  });

  test('status 500 menjadi server dan dapat diulang', () {
    final exception = mapper.map(badResponse(500));

    expect(exception.kind, ErrorKind.server);
    expect(exception.isRetryable, isTrue);
  });

  test('timeout koneksi menjadi timeout', () {
    final exception = mapper.map(
      DioException(
        requestOptions: RequestOptions(path: '/contoh'),
        type: DioExceptionType.connectionTimeout,
      ),
    );

    expect(exception.kind, ErrorKind.timeout);
  });

  test('kegagalan koneksi menjadi network', () {
    final exception = mapper.map(
      DioException(
        requestOptions: RequestOptions(path: '/contoh'),
        type: DioExceptionType.connectionError,
      ),
    );

    expect(exception.kind, ErrorKind.network);
  });

  test('request dibatalkan menjadi cancelled', () {
    final exception = mapper.map(
      DioException(
        requestOptions: RequestOptions(path: '/contoh'),
        type: DioExceptionType.cancel,
      ),
    );

    expect(exception.kind, ErrorKind.cancelled);
  });

  test('AppException diteruskan tanpa dibungkus ulang', () {
    const original = AppException(kind: ErrorKind.validation);

    expect(identical(mapper.map(original), original), isTrue);
  });

  test('error tak dikenal menjadi unknown', () {
    expect(mapper.map(StateError('rusak')).kind, ErrorKind.unknown);
  });

  test('pesan aman tidak membocorkan pesan mentah server', () {
    final exception = mapper.map(
      badResponse(500, <String, dynamic>{'message': 'SQLSTATE: rahasia'}),
    );

    expect(exception.message, isNot(contains('SQLSTATE')));
    expect(exception.serverMessage, contains('SQLSTATE'));
  });
}
