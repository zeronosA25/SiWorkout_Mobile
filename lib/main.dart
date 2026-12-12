import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/routing/app_routes.dart';
import 'core/session/session_manager.dart';
import 'core/storage/secure_key_value_store.dart';
import 'core/storage/token_storage.dart';

/// Titik masuk aplikasi.
///
/// Dependency didaftarkan sekali di sini (bootstrap), bukan tersebar di widget.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final tokenStorage = TokenStorage(FlutterSecureKeyValueStore());
  final session = SessionManager(tokenStorage);

  await session.restore();

  final apiClient = ApiClient(
    config: config,
    tokenStorage: tokenStorage,
    onUnauthorized: () async {
      await session.handleUnauthorized();
      if (Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed<void>(AppRoutes.login);
      }
    },
  );

  Get.put<AppConfig>(config, permanent: true);
  Get.put<TokenStorage>(tokenStorage, permanent: true);
  Get.put<SessionManager>(session, permanent: true);
  Get.put<ApiClient>(apiClient, permanent: true);

  runApp(SiWorkoutApp(session: session));
}
