import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/session/session_manager.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';

import '../../support/fake_secure_key_value_store.dart';

void main() {
  late FakeSecureKeyValueStore store;
  late TokenStorage tokenStorage;

  setUp(() {
    store = FakeSecureKeyValueStore();
    tokenStorage = TokenStorage(store);
  });

  group('TokenStorage', () {
    test('menyimpan dan membaca token', () async {
      await tokenStorage.saveToken('  token-abc  ');

      expect(await tokenStorage.readToken(), 'token-abc');
      expect(store.values[TokenStorage.tokenKey], 'token-abc');
    });

    test('token tidak ada menghasilkan null', () async {
      expect(await tokenStorage.readToken(), isNull);
      expect(await tokenStorage.hasToken(), isFalse);
    });

    test('menolak token kosong', () {
      expect(() => tokenStorage.saveToken('   '), throwsArgumentError);
    });

    test('menghapus token', () async {
      await tokenStorage.saveToken('token-abc');
      await tokenStorage.clearToken();

      expect(await tokenStorage.hasToken(), isFalse);
      expect(store.values, isEmpty);
    });
  });

  group('SessionManager', () {
    test('restore membaca keberadaan token', () async {
      await tokenStorage.saveToken('token-abc');
      final session = SessionManager(tokenStorage);

      await session.restore();

      expect(session.isAuthenticated, isTrue);
    });

    test('restore tanpa token berarti belum masuk', () async {
      final session = SessionManager(tokenStorage);

      await session.restore();

      expect(session.isAuthenticated, isFalse);
    });

    test('restore tetap aman ketika storage gagal', () async {
      store.failOnRead = true;
      final session = SessionManager(tokenStorage);

      await session.restore();

      expect(session.isAuthenticated, isFalse);
    });

    test('signIn menyimpan token dan mengaktifkan sesi', () async {
      final session = SessionManager(tokenStorage);

      await session.signIn('token-abc');

      expect(session.isAuthenticated, isTrue);
      expect(await tokenStorage.readToken(), 'token-abc');
    });

    test('signOut menghapus token dan menonaktifkan sesi', () async {
      await tokenStorage.saveToken('token-abc');
      final session = SessionManager(tokenStorage);
      await session.restore();

      await session.signOut();

      expect(session.isAuthenticated, isFalse);
      expect(await tokenStorage.hasToken(), isFalse);
    });

    test('signOut tetap menonaktifkan sesi walau storage gagal', () async {
      await tokenStorage.saveToken('token-abc');
      final session = SessionManager(tokenStorage);
      await session.restore();
      store.failOnDelete = true;

      await session.signOut();

      expect(session.isAuthenticated, isFalse);
    });
  });
}
