import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('default memakai path /api sesuai D5', () {
      const config = AppConfig();

      expect(config.apiBaseUrl, AppConfig.defaultApiBaseUrl);
      expect(config.apiBaseUrl, endsWith('/api'));
      expect(config.normalizedBaseUrl, 'http://10.0.2.2:8000/api');
      expect(config.isValid, isTrue);
    });

    test('normalisasi menghapus garis miring di akhir', () {
      const config = AppConfig(apiBaseUrl: 'https://simpleworkout.test/api/');

      expect(config.normalizedBaseUrl, 'https://simpleworkout.test/api');
    });

    test('normalisasi memangkas spasi dan menandai base kosong', () {
      const config = AppConfig(apiBaseUrl: '   ');

      expect(config.normalizedBaseUrl, isEmpty);
      expect(config.isValid, isFalse);
    });

    test('timeout eksplisit dan bernilai positif', () {
      const config = AppConfig();

      expect(config.connectTimeout.inSeconds, 15);
      expect(config.receiveTimeout.inSeconds, 30);
    });

    test('fromEnvironment menghasilkan konfigurasi valid', () {
      final config = AppConfig.fromEnvironment();

      expect(config.isValid, isTrue);
      expect(config.apiBaseUrl, AppConfig.defaultApiBaseUrl);
    });
  });
}
