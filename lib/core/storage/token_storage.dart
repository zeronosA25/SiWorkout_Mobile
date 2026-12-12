import 'secure_key_value_store.dart';

/// Menyimpan token autentikasi di secure storage.
///
/// Token tidak boleh disimpan di `shared_preferences` atau file biasa.
class TokenStorage {
  TokenStorage(this._store);

  static const String tokenKey = 'siworkout.auth_token';

  final SecureKeyValueStore _store;

  Future<String?> readToken() async {
    final value = await _store.read(tokenKey);
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  Future<void> saveToken(String token) async {
    final normalized = token.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(token, 'token', 'Token tidak boleh kosong');
    }
    await _store.write(tokenKey, normalized);
  }

  Future<bool> hasToken() async => (await readToken()) != null;

  Future<void> clearToken() => _store.delete(tokenKey);
}
