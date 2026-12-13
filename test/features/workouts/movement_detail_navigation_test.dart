import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/routing/app_pages.dart';
import 'package:siworkout_mobile/core/routing/app_routes.dart';
import 'package:siworkout_mobile/core/session/session_manager.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/features/muscles/controllers/movement_list_controller.dart';
import 'package:siworkout_mobile/features/muscles/presentation/screens/movement_list_screen.dart';
import 'package:siworkout_mobile/features/workouts/bindings/movement_detail_binding.dart';
import 'package:siworkout_mobile/features/workouts/controllers/movement_detail_controller.dart';
import 'package:siworkout_mobile/features/workouts/presentation/screens/movement_detail_screen.dart';

import '../../support/fake_secure_key_value_store.dart';
import '../../support/workout_test_data.dart';

/// Widget player palsu yang mencatat kapan di-dispose.
class _TrackingPlayer extends StatefulWidget {
  const _TrackingPlayer({required this.onDispose});

  final VoidCallback onDispose;

  @override
  State<_TrackingPlayer> createState() => _TrackingPlayerState();
}

class _TrackingPlayerState extends State<_TrackingPlayer> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  Future<WorkoutTestHarness> pumpCatalog(WidgetTester tester) async {
    final harness = WorkoutTestHarness()..register();

    Get.put<MovementListController>(
      MovementListController(
        repository: harness.muscleRepository,
        slug: 'dada',
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: '/latihan/gerakan/dada',
        getPages: <GetPage<dynamic>>[
          GetPage<void>(
            name: AppRoutes.movementList,
            page: () => const MovementListScreen(),
          ),
          GetPage<void>(
            name: AppRoutes.movementDetail,
            page: () => MovementDetailScreen(
              playerBuilder: (id) => _TrackingPlayer(onDispose: () {}),
            ),
            binding: MovementDetailBinding(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    return harness;
  }

  testWidgets('kartu membuka detail dan membawa filter aktif', (tester) async {
    await pumpCatalog(tester);

    await tester.tap(find.text('Barbell Bench Press'));
    await tester.pumpAndSettle();

    expect(Get.parameters['slug'], 'barbell-bench-press');
    expect(Get.parameters['tipe'], 'gym');
    expect(Get.currentRoute,
        startsWith('/latihan/gerakan/barbell-bench-press/detail'));
    expect(find.text('Kesalahan Umum'), findsOneWidget);
  });

  testWidgets('filter Home diteruskan ke detail', (tester) async {
    await pumpCatalog(tester);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Push Up'));
    await tester.pumpAndSettle();

    expect(Get.parameters['slug'], 'push-up');
    expect(Get.parameters['tipe'], 'home');
  });

  testWidgets('Selanjutnya mengganti route dan URL slug aktif', (tester) async {
    await pumpCatalog(tester);

    await tester.tap(find.text('Barbell Bench Press'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Selanjutnya'));
    await tester.pumpAndSettle();

    expect(Get.parameters['slug'], 'cable-fly');
    expect(Get.parameters['tipe'], 'gym');
    expect(Get.currentRoute, startsWith('/latihan/gerakan/cable-fly/detail'));
    expect(
      Get.isRegistered<MovementDetailController>(
        tag: 'barbell-bench-press',
      ),
      isFalse,
    );
    expect(
      Get.isRegistered<MovementDetailController>(tag: 'cable-fly'),
      isTrue,
    );
  });

  testWidgets('Selanjutnya lalu back kembali ke daftar tanpa detail ganda', (
    tester,
  ) async {
    await pumpCatalog(tester);

    await tester.tap(find.text('Barbell Bench Press'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Selanjutnya'));
    await tester.pumpAndSettle();

    final popped = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(popped, isTrue);
    expect(Get.currentRoute, '/latihan/gerakan/dada');
    expect(find.text('Barbell Bench Press'), findsOneWidget);
    expect(find.text('Cable Fly'), findsOneWidget);
    expect(find.text('Kesalahan Umum'), findsNothing);
  });

  testWidgets('route detail tanpa filter memakai seluruh gerakan otot', (
    tester,
  ) async {
    final harness = WorkoutTestHarness()..register();

    Get.put<MovementListController>(
      MovementListController(
        repository: harness.muscleRepository,
        slug: 'dada',
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: '/latihan/gerakan/dada',
        getPages: <GetPage<dynamic>>[
          GetPage<void>(
            name: AppRoutes.movementList,
            page: () => const MovementListScreen(),
          ),
          GetPage<void>(
            name: AppRoutes.movementDetail,
            page: () => MovementDetailScreen(
              playerBuilder: (id) => const SizedBox(),
            ),
            binding: MovementDetailBinding(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    Get.toNamed<void>(
      AppRoutes.movementDetailPath('push-up'),
    );
    await tester.pumpAndSettle();

    expect(Get.parameters['tipe'], isNull);
    expect(find.text('Sebelumnya'), findsOneWidget);
    expect(find.text('Selanjutnya'), findsOneWidget);
  });

  testWidgets('player lama di-dispose saat route detail diganti', (
    tester,
  ) async {
    var disposed = false;
    final harness = WorkoutTestHarness()..register();

    Get.put<MovementListController>(
      MovementListController(
        repository: harness.muscleRepository,
        slug: 'dada',
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: '/latihan/gerakan/dada',
        getPages: <GetPage<dynamic>>[
          GetPage<void>(
            name: AppRoutes.movementList,
            page: () => const MovementListScreen(),
          ),
          GetPage<void>(
            name: AppRoutes.movementDetail,
            page: () => MovementDetailScreen(
              playerBuilder: (id) => _TrackingPlayer(
                onDispose: () => disposed = true,
              ),
            ),
            binding: MovementDetailBinding(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Barbell Bench Press'));
    await tester.pumpAndSettle();
    expect(disposed, isFalse);

    await tester.tap(find.text('Selanjutnya'));
    await tester.pumpAndSettle();

    expect(disposed, isTrue);
  });

  testWidgets('tamu diarahkan ke login saat membuka detail', (tester) async {
    final session = SessionManager(
      TokenStorage(FakeSecureKeyValueStore()),
    );
    await session.restore();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: AppRoutes.movementDetailPath(
          'barbell-bench-press',
          type: 'gym',
        ),
        getPages: createAppPages(session),
      ),
    );
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.login);
    expect(
      find.text('Halaman masuk akan diimplementasikan pada Sprint 6.'),
      findsOneWidget,
    );
  });
}
