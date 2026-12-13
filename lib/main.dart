import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/routing/app_routes.dart';
import 'core/session/session_manager.dart';
import 'core/storage/secure_key_value_store.dart';
import 'core/storage/token_storage.dart';
import 'data/providers/muscle_remote_provider.dart';
import 'data/providers/schedule_remote_provider.dart';
import 'data/providers/workout_remote_provider.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/muscle_repository.dart';
import 'data/repositories/workout_repository.dart';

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

  final muscleRepository = MuscleRepository(
    remote: MuscleRemoteProvider(apiClient),
  );
  final catalogRepository = CatalogRepository(
    muscleRepository: muscleRepository,
    scheduleRemoteProvider: ScheduleRemoteProvider(apiClient),
  );
  final workoutRepository = WorkoutRepository(
    remote: WorkoutRemoteProvider(apiClient),
  );

  Get.put<AppConfig>(config, permanent: true);
  Get.put<TokenStorage>(tokenStorage, permanent: true);
  Get.put<SessionManager>(session, permanent: true);
  Get.put<ApiClient>(apiClient, permanent: true);
  Get.put<MuscleRepository>(muscleRepository, permanent: true);
  Get.put<CatalogRepository>(catalogRepository, permanent: true);
  Get.put<WorkoutRepository>(workoutRepository, permanent: true);

  runApp(SiWorkoutApp(session: session));
}
