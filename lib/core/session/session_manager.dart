import 'package:get/get.dart';

import '../storage/token_storage.dart';

/// Status sesi aplikasi.
///
/// Sprint 1 belum memiliki autentikasi nyata; status hanya diturunkan dari
/// keberadaan token di secure storage.
class SessionManager extends GetxService {
  SessionManager(this._tokenStorage);

  final TokenStorage _tokenStorage;
  final RxBool _isAuthenticated = false.obs;

  bool get isAuthenticated => _isAuthenticated.value;

  /// Memulihkan status sesi saat aplikasi dibuka.
  ///
  /// Kegagalan storage diperlakukan sebagai belum masuk.
  Future<void> restore() async {
    try {
      _isAuthenticated.value = await _tokenStorage.hasToken();
    } catch (_) {
      _isAuthenticated.value = false;
    }
  }

  Future<void> signIn(String token) async {
    await _tokenStorage.saveToken(token);
    _isAuthenticated.value = true;
  }

  /// Menghapus sesi tanpa menyentuh antrean checklist/outbox.
  Future<void> signOut() async {
    try {
      await _tokenStorage.clearToken();
    } catch (_) {
      // Token mungkin sudah tidak ada; status sesi tetap harus dihapus.
    }
    _isAuthenticated.value = false;
  }

  /// Dipanggil saat server membalas 401.
  Future<void> handleUnauthorized() => signOut();
}
