import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/app.dart';
import 'package:siworkout_mobile/core/session/session_manager.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';
import 'package:siworkout_mobile/features/home/controllers/home_controller.dart';
import 'package:siworkout_mobile/shared/widgets/app_bottom_navigation_bar.dart';

import 'support/catalog_test_data.dart';
import 'support/fake_secure_key_value_store.dart';

Future<SessionManager> _createSession({required bool authenticated}) async {
  final store = FakeSecureKeyValueStore(
    initialValues: authenticated
        ? <String, String>{TokenStorage.tokenKey: 'token-abc'}
        : <String, String>{},
  );
  final session = SessionManager(TokenStorage(store));
  await session.restore();
  return session;
}

Finder _navLabel(String label) {
  return find.descendant(
    of: find.byType(AppBottomNavigationBar),
    matching: find.text(label),
  );
}

Future<CatalogTestHarness> _pumpAuthenticatedApp(
  WidgetTester tester,
  SessionManager session,
) async {
  final harness = CatalogTestHarness()..register();
  await tester.pumpWidget(SiWorkoutApp(session: session));
  await tester.pumpAndSettle();
  return harness;
}

void _setPortraitSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  testWidgets('pengguna terautentikasi melihat app shell dan empat tab', (
    tester,
  ) async {
    final session = await _createSession(authenticated: true);

    await _pumpAuthenticatedApp(tester, session);

    expect(find.text('Halo!'), findsOneWidget);
    expect(find.text('Akses Cepat'), findsOneWidget);
    expect(_navLabel('Beranda'), findsOneWidget);
    expect(_navLabel('Latihan'), findsOneWidget);
    expect(_navLabel('Jadwal'), findsOneWidget);
    expect(_navLabel('Profil'), findsOneWidget);
    expect(
      find.text('You have pushed the button this many times:'),
      findsNothing,
    );
  });

  testWidgets('tab dapat berpindah tanpa kehilangan state shell', (
    tester,
  ) async {
    final session = await _createSession(authenticated: true);

    await _pumpAuthenticatedApp(tester, session);

    await tester.tap(_navLabel('Latihan'));
    await tester.pumpAndSettle();

    expect(find.text('Peta Tubuh'), findsOneWidget);
    expect(find.text('Halo!'), findsNothing);

    await tester.tap(_navLabel('Jadwal'));
    await tester.pumpAndSettle();

    expect(
      find.text('Daftar jadwal dan checklist akan hadir pada Sprint 5.'),
      findsOneWidget,
    );

    await tester.tap(_navLabel('Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Profil segera hadir'), findsOneWidget);

    await tester.tap(_navLabel('Beranda'));
    await tester.pumpAndSettle();

    expect(find.text('Halo!'), findsOneWidget);
    expect(Get.find<HomeController>().stats.value?.totalMovements, 7);
  });

  testWidgets('pengguna tanpa token diarahkan ke halaman masuk', (
    tester,
  ) async {
    final session = await _createSession(authenticated: false);

    await tester.pumpWidget(SiWorkoutApp(session: session));
    await tester.pumpAndSettle();

    expect(
      find.text('Halaman masuk akan diimplementasikan pada Sprint 6.'),
      findsOneWidget,
    );
    expect(find.text('Halo!'), findsNothing);
    expect(find.byType(AppBottomNavigationBar), findsNothing);
  });

  testWidgets('layout portrait 320x568 tidak overflow', (tester) async {
    _setPortraitSize(tester, const Size(320, 568));
    final session = await _createSession(authenticated: true);

    await _pumpAuthenticatedApp(tester, session);

    for (final label in <String>['Latihan', 'Jadwal', 'Profil', 'Beranda']) {
      await tester.tap(_navLabel(label));
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('layout portrait 360x800 tidak overflow', (tester) async {
    _setPortraitSize(tester, const Size(360, 800));
    final session = await _createSession(authenticated: true);

    await _pumpAuthenticatedApp(tester, session);

    for (final label in <String>['Latihan', 'Jadwal', 'Profil', 'Beranda']) {
      await tester.tap(_navLabel(label));
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });
}
