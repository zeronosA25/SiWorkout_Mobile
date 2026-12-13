import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/features/muscles/controllers/movement_list_controller.dart';
import 'package:siworkout_mobile/features/muscles/presentation/screens/movement_list_screen.dart';
import 'package:siworkout_mobile/features/muscles/presentation/widgets/movement_card.dart';

import '../../support/catalog_test_data.dart';
import '../../support/fake_muscle_remote_provider.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  Future<MovementListController> pumpList(
    WidgetTester tester, {
    MovementListController? controller,
  }) async {
    final harness = CatalogTestHarness();
    harness.register();
    final resolved = controller ??
        MovementListController(
          repository: harness.muscleRepository,
          slug: 'dada',
        );
    Get.put<MovementListController>(resolved);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        home: const MovementListScreen(),
      ),
    );
    await tester.pumpAndSettle();
    return resolved;
  }

  testWidgets('default Gym menampilkan gerakan gym dan target otot', (
    tester,
  ) async {
    await pumpList(tester);

    expect(find.text('Dada'), findsOneWidget);
    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsOneWidget);
    expect(find.text('Cable Fly'), findsOneWidget);
    expect(find.text('Push Up'), findsNothing);
    expect(find.text('Target: Dada'), findsNWidgets(2));
  });

  testWidgets('filter Home mengganti daftar gerakan', (tester) async {
    final controller = await pumpList(tester);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(controller.filter.value, MovementType.home);
    expect(find.text('Push Up'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsNothing);
    expect(find.text('Target: Dada'), findsOneWidget);
  });

  testWidgets('empty state muncul saat filter tidak punya hasil', (
    tester,
  ) async {
    final harness = CatalogTestHarness();
    harness.register();
    Get.put<MovementListController>(
      MovementListController(
          repository: harness.muscleRepository, slug: 'leher'),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        home: const MovementListScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada gerakan'), findsOneWidget);
    expect(find.textContaining('otot Leher'), findsOneWidget);
  });

  testWidgets('kartu gerakan dapat ditekan tanpa chevron tambahan', (
    tester,
  ) async {
    await pumpList(tester);

    expect(find.byIcon(Icons.chevron_right), findsNothing);
    final inkWell = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(MovementCard).first,
        matching: find.byType(InkWell),
      ),
    );
    expect(inkWell.onTap, isNotNull);
  });

  testWidgets('error state dan retry memuat ulang detail', (tester) async {
    final harness = CatalogTestHarness(
      muscleProvider: FakeMuscleRemoteProvider(
        muscles: sampleMuscles,
        details: sampleDetails,
        detailError: const AppException(kind: ErrorKind.network),
      ),
    );
    harness.register();
    Get.put<MovementListController>(
      MovementListController(
        repository: harness.muscleRepository,
        slug: 'dada',
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        home: const MovementListScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terjadi kesalahan'), findsOneWidget);

    harness.muscleProvider.detailError = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Barbell Bench Press'), findsOneWidget);
  });
}
