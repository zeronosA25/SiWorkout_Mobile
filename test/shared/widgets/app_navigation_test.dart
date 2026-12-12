import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:siworkout_mobile/shared/widgets/app_top_bar.dart';

void main() {
  group('AppTopBar', () {
    testWidgets('menampilkan judul dan aksi', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            appBar: AppTopBar(
              title: 'Profil',
              actions: <Widget>[
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: 'Pengaturan',
                ),
              ],
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.text('Profil'), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      expect(const AppTopBar(title: 'Profil').preferredSize.height, 64);
    });

    testWidgets('menampilkan tombol kembali saat showBack aktif', (
      tester,
    ) async {
      final navigatorKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          navigatorKey: navigatorKey,
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );

      navigatorKey.currentState?.push(
        MaterialPageRoute<void>(
          builder: (context) => const Scaffold(
            appBar: AppTopBar(title: 'Detail', showBack: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Detail'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    });
  });

  group('AppBottomNavigationBar', () {
    testWidgets('menampilkan empat tab dan memanggil callback', (tester) async {
      var selectedIndex = -1;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            bottomNavigationBar: AppBottomNavigationBar(
              currentIndex: 0,
              onTap: (index) => selectedIndex = index,
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      for (final label in <String>['Beranda', 'Latihan', 'Jadwal', 'Profil']) {
        expect(find.text(label), findsOneWidget);
      }

      final barSize = tester.getSize(find.byType(BottomNavigationBar));
      expect(barSize.height, greaterThanOrEqualTo(48));

      await tester.tap(find.text('Jadwal'));
      await tester.pump();

      expect(selectedIndex, 2);
    });
  });
}
