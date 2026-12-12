import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/network/safe_log_interceptor.dart';

class _LogCollector {
  final List<String> lines = <String>[];

  void call(String line) => lines.add(line);

  String get output => lines.join('\n');
}

/// Handler error yang tidak melengkapi future agar test tidak menghasilkan
/// unhandled asynchronous error.
class _RecordingErrorHandler extends ErrorInterceptorHandler {
  DioException? captured;

  @override
  void next(DioException err) {
    captured = err;
  }
}

RequestOptions _options(String path, {String method = 'GET'}) {
  return RequestOptions(
    path: path,
    method: method,
    baseUrl: 'https://simpleworkout.test',
  );
}

void main() {
  group('SafeLogInterceptor.sanitizeUri', () {
    test('menyamarkan token pada query parameter', () {
      final uri = Uri.parse(
        'https://simpleworkout.test/profil?token=rahasia123&page=2',
      );

      final result = SafeLogInterceptor.sanitizeUri(uri);

      expect(result, contains('token=[REDACTED]'));
      expect(result, contains('page=2'));
      expect(result, isNot(contains('rahasia123')));
      expect(result, startsWith('https://simpleworkout.test/profil'));
    });

    test('menyamarkan password pada query parameter', () {
      final uri =
          Uri.parse('https://simpleworkout.test/login?password=hunter2');

      final result = SafeLogInterceptor.sanitizeUri(uri);

      expect(result, contains('password=[REDACTED]'));
      expect(result, isNot(contains('hunter2')));
    });

    test('menyamarkan variasi nama API key', () {
      for (final key in <String>['api_key', 'api-key', 'apikey']) {
        final uri = Uri.parse('https://simpleworkout.test/data?$key=SECRET');

        final result = SafeLogInterceptor.sanitizeUri(uri);

        expect(result, contains('$key=[REDACTED]'), reason: key);
        expect(result, isNot(contains('SECRET')), reason: key);
      }
    });

    test('menyamarkan client_secret dan token turunan', () {
      for (final key in <String>[
        'client_secret',
        'access_token',
        'refresh_token'
      ]) {
        final uri = Uri.parse('https://simpleworkout.test/auth?$key=SECRET');

        final result = SafeLogInterceptor.sanitizeUri(uri);

        expect(result, contains('$key=[REDACTED]'), reason: key);
        expect(result, isNot(contains('SECRET')), reason: key);
      }
    });

    test('pencocokan nama parameter tidak case-sensitive', () {
      for (final key in <String>[
        'ToKeN',
        'PASSWORD',
        'Api_Key',
        'CLIENT_SECRET',
      ]) {
        final uri = Uri.parse(
          'https://simpleworkout.test/auth?$key=nilai-rahasia-xyz',
        );

        final result = SafeLogInterceptor.sanitizeUri(uri);

        expect(result, contains('[REDACTED]'), reason: key);
        expect(result, isNot(contains('nilai-rahasia-xyz')), reason: key);
      }
    });

    test('query parameter biasa tetap terlihat', () {
      final uri = Uri.parse(
        'https://simpleworkout.test/movements?tipe=gym&page=2&q=lari',
      );

      final result = SafeLogInterceptor.sanitizeUri(uri);

      expect(result, contains('tipe=gym'));
      expect(result, contains('page=2'));
      expect(result, contains('q=lari'));
      expect(result, isNot(contains(SafeLogInterceptor.redacted)));
    });

    test('query parameter berulang tetap berstruktur', () {
      final uri = Uri.parse(
        'https://simpleworkout.test/auth?token=a&token=b&page=2',
      );

      final result = SafeLogInterceptor.sanitizeUri(uri);

      expect(
        'token=${SafeLogInterceptor.redacted}'.allMatches(result).length,
        2,
      );
      expect(result, contains('page=2'));
      expect(result, isNot(contains('token=a')));
      expect(result, isNot(contains('token=b')));
    });

    test('parameter tanpa nilai tidak diubah', () {
      final uri = Uri.parse('https://simpleworkout.test/auth?token&page=1');

      final result = SafeLogInterceptor.sanitizeUri(uri);

      expect(result, 'https://simpleworkout.test/auth?token&page=1');
    });

    test('URI tanpa query tidak berubah', () {
      final uri = Uri.parse('https://simpleworkout.test/muscles/gym');

      expect(SafeLogInterceptor.sanitizeUri(uri), uri.toString());
    });
  });

  group('SafeLogInterceptor hook', () {
    late _LogCollector collector;
    late SafeLogInterceptor interceptor;

    setUp(() {
      collector = _LogCollector();
      interceptor = SafeLogInterceptor(
        enabled: true,
        logger: collector.call,
      );
    });

    test('log request tidak mencetak nilai rahasia', () {
      final options = _options(
        '/login?access_token=abc123&page=2',
        method: 'POST',
      );

      interceptor.onRequest(options, RequestInterceptorHandler());

      expect(collector.output, contains('access_token=[REDACTED]'));
      expect(collector.output, contains('page=2'));
      expect(collector.output, isNot(contains('abc123')));
    });

    test('log response tidak mencetak nilai rahasia', () {
      final options = _options('/profil?api_key=SECRETKEY');
      final response = Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        data: <String, dynamic>{'ok': true},
      );

      interceptor.onResponse(response, ResponseInterceptorHandler());

      expect(collector.output, contains('api_key=[REDACTED]'));
      expect(collector.output, isNot(contains('SECRETKEY')));
    });

    test('log error tidak mencetak nilai rahasia', () {
      final options = _options('/profil?password=hunter2&token=abc123');
      final error = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 401,
        ),
      );

      interceptor.onError(error, _RecordingErrorHandler());

      expect(collector.output, contains('password=[REDACTED]'));
      expect(collector.output, contains('token=[REDACTED]'));
      expect(collector.output, isNot(contains('hunter2')));
      expect(collector.output, isNot(contains('abc123')));
    });

    test('URI asli milik Dio tidak berubah setelah logging', () {
      final options = _options('/profil?token=rahasia123&page=2');
      final beforeUri = options.uri.toString();
      final beforePath = options.path;

      interceptor.onRequest(options, RequestInterceptorHandler());

      expect(options.uri.toString(), beforeUri);
      expect(options.path, beforePath);
      expect(options.uri.queryParameters['token'], 'rahasia123');
    });

    test('logging nonaktif tidak menghasilkan log', () {
      final disabled = SafeLogInterceptor(
        enabled: false,
        logger: collector.call,
      );
      final options = _options('/profil?token=rahasia123');

      disabled.onRequest(options, RequestInterceptorHandler());

      expect(collector.lines, isEmpty);
    });

    test('header sensitif tetap disamarkan', () {
      final options = _options('/profil')
        ..headers['Authorization'] = 'Bearer token-rahasia';

      interceptor.onRequest(options, RequestInterceptorHandler());

      expect(collector.output, contains(SafeLogInterceptor.redacted));
      expect(collector.output, isNot(contains('token-rahasia')));
    });
  });
}
