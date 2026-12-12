import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/features/home/controllers/home_controller.dart';
import 'package:siworkout_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:siworkout_mobile/features/muscles/controllers/movement_list_controller.dart';
import 'package:siworkout_mobile/features/muscles/controllers/muscle_map_controller.dart';
import 'package:siworkout_mobile/features/muscles/presentation/screens/movement_list_screen.dart';
import 'package:siworkout_mobile/features/muscles/presentation/screens/muscle_map_screen.dart';
import 'package:siworkout_mobile/features/shell/controllers/shell_controller.dart';

import '../support/catalog_test_data.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  void setPortraitSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final size in <Size>[const Size(320, 568), const Size(360, 800)]) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('Home $label tidak overflow', (tester) async {
      setPortraitSize(tester, size);
      final harness = CatalogTestHarness();
      harness.register();
      Get.put<ShellController>(ShellController());
      Get.put<HomeController>(
        HomeController(repository: harness.catalogRepository),
      );

      await pumpScreen(tester, const Scaffold(body: HomeScreen()));

      expect(tester.takeException(), isNull);
      expect(find.text('Halo!'), findsOneWidget);
    });

    testWidgets('Peta Tubuh $label tidak overflow', (tester) async {
      setPortraitSize(tester, size);
      final harness = CatalogTestHarness();
      harness.register();
      Get.put<MuscleMapController>(
        MuscleMapController(repository: harness.muscleRepository),
      );

      await pumpScreen(tester, const Scaffold(body: MuscleMapScreen()));

      expect(tester.takeException(), isNull);
      expect(find.text('Peta Tubuh'), findsOneWidget);
    });

    testWidgets('Daftar Gerakan $label tidak overflow', (tester) async {
      setPortraitSize(tester, size);
      final harness = CatalogTestHarness();
      harness.register();
      Get.put<MovementListController>(
        MovementListController(
          repository: harness.muscleRepository,
          slug: 'dada',
        ),
      );

      await pumpScreen(tester, const MovementListScreen());

      expect(tester.takeException(), isNull);
      expect(find.text('Dada'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
