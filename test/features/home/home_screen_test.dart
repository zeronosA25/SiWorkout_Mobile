import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/features/home/controllers/home_controller.dart';
import 'package:siworkout_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:siworkout_mobile/features/shell/controllers/shell_controller.dart';

import '../../support/catalog_test_data.dart';
import '../../support/fake_muscle_remote_provider.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  Future<CatalogTestHarness> pumpHome(WidgetTester tester) async {
    final harness = CatalogTestHarness();
    harness.register();
    Get.put<ShellController>(ShellController());
    Get.put<HomeController>(
        HomeController(repository: harness.catalogRepository));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return harness;
  }

  testWidgets('Home menampilkan sapaan, statistik, dan akses cepat', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('Halo!'), findsOneWidget);
    expect(find.text('Siap semangat latihan hari ini?'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Gerakan'), findsOneWidget);
    expect(find.text('Otot'), findsOneWidget);
    // Label statistik dan akses cepat sama-sama memakai teks "Jadwal".
    expect(find.text('Jadwal'), findsNWidgets(2));
    expect(find.text('Mulai Latihan Sekarang!'), findsOneWidget);
    expect(find.text('Akses Cepat'), findsOneWidget);
    expect(find.text('Peta Tubuh'), findsOneWidget);
    expect(find.text('FAQ'), findsNothing);
    expect(find.text('Kalori'), findsNothing);
    expect(find.text('Rekomendasi Untukmu'), findsNothing);
  });

  testWidgets('akses cepat Peta Tubuh berpindah ke tab Latihan', (
    tester,
  ) async {
    await pumpHome(tester);
    final shell = Get.find<ShellController>();

    await tester.tap(find.text('Peta Tubuh'));
    await tester.pumpAndSettle();

    expect(shell.currentIndex, 1);
  });

  testWidgets('error state menampilkan pesan aman dan retry', (tester) async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        muscles: sampleMuscles,
        details: sampleDetails,
        detailError: const AppException(kind: ErrorKind.timeout),
      ),
    );
    harness.register();
    Get.put<ShellController>(ShellController());
    Get.put<HomeController>(
        HomeController(repository: harness.catalogRepository));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terjadi kesalahan'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    harness.muscleProvider.detailError = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Halo!'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });
}
