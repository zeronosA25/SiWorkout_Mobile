import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/routing/app_routes.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/features/workouts/bindings/movement_detail_binding.dart';
import 'package:siworkout_mobile/features/workouts/presentation/screens/movement_detail_screen.dart';

import '../support/workout_test_data.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size, {
    String slug = 'barbell-bench-press',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = WorkoutTestHarness()..register();
    expect(harness.workoutRepository, isNotNull);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: AppRoutes.movementDetailPath(slug, type: 'gym'),
        getPages: <GetPage<dynamic>>[
          GetPage<void>(
            name: AppRoutes.movementDetail,
            page: () => MovementDetailScreen(
              playerBuilder: (id) => const SizedBox.expand(),
            ),
            binding: MovementDetailBinding(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('detail tidak overflow pada 320x568', (tester) async {
    await pumpAtSize(tester, const Size(320, 568));

    expect(tester.takeException(), isNull);
    expect(find.text('Deskripsi'), findsOneWidget);
  });

  testWidgets('detail tidak overflow pada 360x800', (tester) async {
    await pumpAtSize(tester, const Size(360, 800));

    expect(tester.takeException(), isNull);
    expect(find.text('Deskripsi'), findsOneWidget);
  });
}
