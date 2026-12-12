import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_colors.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/shared/widgets/app_card.dart';
import 'package:siworkout_mobile/shared/widgets/app_chip.dart';

Future<void> _pumpWidget(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: Center(child: child),
      ),
    ),
  );
}

void main() {
  group('AppChip', () {
    testWidgets('chip terpilih memakai warna primary dan dapat ditekan', (
      tester,
    ) async {
      var taps = 0;

      await _pumpWidget(
        tester,
        AppChip(
          label: 'Gym',
          selected: true,
          onTap: () => taps++,
        ),
      );

      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AppChip),
              matching: find.byType(Material),
            )
            .first,
      );

      expect(material.color, AppColors.primary);

      await tester.tap(find.text('Gym'));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('chip tidak terpilih memakai warna surface', (tester) async {
      await _pumpWidget(tester, const AppChip(label: 'Home'));

      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AppChip),
              matching: find.byType(Material),
            )
            .first,
      );

      expect(material.color, AppColors.surface);
    });
  });

  group('AppCard', () {
    testWidgets('menampilkan isi dan memanggil callback saat ditekan', (
      tester,
    ) async {
      var taps = 0;

      await _pumpWidget(
        tester,
        AppCard(
          onTap: () => taps++,
          child: const Text('Konten kartu'),
        ),
      );

      expect(find.text('Konten kartu'), findsOneWidget);

      await tester.tap(find.text('Konten kartu'));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('memakai warna surface dan border tema', (tester) async {
      await _pumpWidget(
        tester,
        const AppCard(child: Text('Kartu')),
      );

      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AppCard),
              matching: find.byType(Material),
            )
            .first,
      );
      final shape = material.shape! as RoundedRectangleBorder;

      expect(material.color, AppColors.surface);
      expect(shape.side.color, AppColors.border);
      expect(shape.side.width, 1);
    });
  });
}
