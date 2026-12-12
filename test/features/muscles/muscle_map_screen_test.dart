import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/features/muscles/controllers/muscle_map_controller.dart';
import 'package:siworkout_mobile/features/muscles/presentation/screens/muscle_map_screen.dart';
import 'package:siworkout_mobile/features/muscles/presentation/widgets/body_map_figure.dart';

import '../../support/catalog_test_data.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  Future<CatalogTestHarness> pumpMap(WidgetTester tester) async {
    // Layar tinggi agar seluruh isi ListView (siluet, chip, tombol) terbangun.
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final harness = CatalogTestHarness();
    harness.register();
    final controller = MuscleMapController(
      repository: harness.muscleRepository,
    );
    Get.put<MuscleMapController>(controller);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: MuscleMapScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('Peta Tubuh menampilkan seluruh otot termasuk slug tak dikenal', (
    tester,
  ) async {
    await pumpMap(tester);

    expect(find.text('Peta Tubuh'), findsOneWidget);
    expect(find.text('DEPAN'), findsOneWidget);
    expect(find.text('BELAKANG'), findsOneWidget);
    expect(find.text('Bahu'), findsOneWidget);
    expect(find.text('Dada'), findsOneWidget);
    expect(find.text('Leher'), findsOneWidget);
    expect(find.text('Punggung'), findsOneWidget);
    expect(find.text('Mulai Latihan'), findsOneWidget);
    expect(find.byType(BodyMapFigure), findsNWidgets(2));
  });

  testWidgets('memilih otot memperbarui state controller', (tester) async {
    await pumpMap(tester);
    final controller = Get.find<MuscleMapController>();

    expect(controller.selectedSlug.value, 'bahu');

    await tester.tap(find.text('Dada'));
    await tester.pumpAndSettle();

    expect(controller.selectedSlug.value, 'dada');

    await tester.tap(find.text('Leher'));
    await tester.pumpAndSettle();

    expect(controller.selectedSlug.value, 'leher');
    expect(bodyRegionForSlug('leher'), BodyRegion.none);
  });

  testWidgets('slug tak dikenal tidak membuat siluet gagal dirender', (
    tester,
  ) async {
    await pumpMap(tester);

    await tester.tap(find.text('Leher'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
