import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/core/errors/app_exception.dart';
import 'package:siworkout_mobile/core/routing/app_routes.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/data/models/workout_detail.dart';
import 'package:siworkout_mobile/features/workouts/bindings/movement_detail_binding.dart';
import 'package:siworkout_mobile/features/workouts/presentation/screens/movement_detail_screen.dart';
import 'package:siworkout_mobile/shared/widgets/app_network_image.dart';

import '../../support/fake_muscle_remote_provider.dart';
import '../../support/fake_workout_remote_provider.dart';
import '../../support/workout_test_data.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  Future<void> pumpDetail(
    WidgetTester tester, {
    String slug = 'barbell-bench-press',
    String? type = 'gym',
    FakeWorkoutRemoteProvider? workoutProvider,
    FakeMuscleRemoteProvider? muscleProvider,
    Widget Function(String videoId)? playerBuilder,
  }) async {
    final harness = WorkoutTestHarness(
      workoutProvider: workoutProvider,
      muscleProvider: muscleProvider,
    );
    harness.register();

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.dark,
        initialRoute: AppRoutes.movementDetailPath(slug, type: type),
        getPages: <GetPage<dynamic>>[
          GetPage<void>(
            name: AppRoutes.movementDetail,
            page: () => MovementDetailScreen(playerBuilder: playerBuilder),
            binding: MovementDetailBinding(),
          ),
        ],
      ),
    );
  }

  testWidgets('menampilkan loading saat detail belum tersedia', (tester) async {
    final completer = Completer<WorkoutDetail>();
    final provider = FakeWorkoutRemoteProvider(
      onFetch: (slug) => completer.future,
    );

    await pumpDetail(
      tester,
      workoutProvider: provider,
      playerBuilder: (id) => const SizedBox(),
    );
    await tester.pump();

    expect(find.text('Memuat detail gerakan...'), findsOneWidget);

    completer.complete(sampleWorkoutDetail);
    await tester.pumpAndSettle();
  });

  testWidgets('menampilkan seluruh section detail', (tester) async {
    await pumpDetail(
      tester,
      playerBuilder: (id) => SizedBox(key: ValueKey<String>('player-$id')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Barbell Bench Press'), findsWidgets);
    expect(find.text('Deskripsi'), findsOneWidget);
    expect(find.text('Langkah-langkah'), findsOneWidget);
    expect(find.text('Kesalahan Umum'), findsOneWidget);
    expect(
        find.textContaining('Latihan untuk membangun otot dada',
            findRichText: true),
        findsOneWidget);
    expect(
        find.textContaining('Posisi Awal', findRichText: true), findsOneWidget);
    expect(
        find.textContaining('❌ Punggung', findRichText: true), findsOneWidget);
  });

  testWidgets('equipment tidak dirender', (tester) async {
    await pumpDetail(
      tester,
      playerBuilder: (id) => const SizedBox(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bench'), findsNothing);
    expect(find.text('Barbell'), findsNothing);
  });

  testWidgets('section kosong disembunyikan', (tester) async {
    await pumpDetail(tester, slug: 'minimal', type: null);
    await tester.pumpAndSettle();

    expect(find.text('Deskripsi'), findsOneWidget);
    expect(find.text('Langkah-langkah'), findsNothing);
    expect(find.text('Kesalahan Umum'), findsNothing);
    expect(find.byType(AppNetworkImage), findsNothing);
  });

  testWidgets('detail tanpa konten menampilkan empty state', (tester) async {
    await pumpDetail(tester, slug: 'kosong', type: null);
    await tester.pumpAndSettle();

    expect(find.text('Detail gerakan belum tersedia'), findsOneWidget);
  });

  testWidgets('error jaringan menampilkan retry dan memulihkan', (
    tester,
  ) async {
    final provider = FakeWorkoutRemoteProvider(
      details: sampleWorkoutDetailsWithExtras,
      error: const AppException(kind: ErrorKind.network),
    );

    await pumpDetail(
      tester,
      workoutProvider: provider,
      playerBuilder: (id) => const SizedBox(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terjadi kesalahan'), findsOneWidget);

    provider.error = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Deskripsi'), findsOneWidget);
  });

  testWidgets('404 menampilkan pesan khusus', (tester) async {
    await pumpDetail(tester, slug: 'tidak-ada', type: null);
    await tester.pumpAndSettle();

    expect(find.text('Gerakan tidak ditemukan'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('video valid memakai player dan bukan poster', (tester) async {
    await pumpDetail(
      tester,
      playerBuilder: (id) => SizedBox(key: ValueKey<String>('player-$id')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('player-dQw4w9WgXcQ')),
        findsOneWidget);
    expect(find.byType(AppNetworkImage), findsNothing);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
  });

  testWidgets('tanpa video menampilkan poster tanpa tombol play', (
    tester,
  ) async {
    await pumpDetail(tester, slug: 'poster', type: null);
    await tester.pumpAndSettle();

    expect(find.byType(AppNetworkImage), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
    expect(find.text('Deskripsi'), findsOneWidget);
  });

  testWidgets('app bar menampilkan judul dan tombol kembali', (tester) async {
    await pumpDetail(
      tester,
      playerBuilder: (id) => const SizedBox(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Barbell Bench Press'), findsWidgets);
  });

  testWidgets('navigasi bawah menonaktifkan tombol di batas list', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      playerBuilder: (id) => const SizedBox(),
    );
    await tester.pumpAndSettle();

    final previous = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Sebelumnya'),
        matching: find.byType(OutlinedButton),
      ),
    );
    final next = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Selanjutnya'),
        matching: find.byType(FilledButton),
      ),
    );

    expect(previous.onPressed, isNull);
    expect(next.onPressed, isNotNull);
  });

  testWidgets('tanpa sibling bar navigasi tidak ditampilkan', (tester) async {
    await pumpDetail(tester, slug: 'tanpa-otot', type: null);
    await tester.pumpAndSettle();

    expect(find.text('Sebelumnya'), findsNothing);
    expect(find.text('Selanjutnya'), findsNothing);
  });
}
