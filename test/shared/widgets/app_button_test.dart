import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_colors.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/shared/widgets/app_button.dart';

Future<void> _pumpButton(WidgetTester tester, AppButton button) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: button,
        ),
      ),
    ),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('varian primary memanggil callback', (tester) async {
      var taps = 0;

      await _pumpButton(
        tester,
        AppButton(
          label: 'Simpan',
          onPressed: () => taps++,
        ),
      );

      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Simpan'), findsOneWidget);

      await tester.tap(find.text('Simpan'));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('varian outline memakai OutlinedButton', (tester) async {
      await _pumpButton(
        tester,
        AppButton(
          label: 'Batal',
          onPressed: () {},
          variant: AppButtonVariant.outline,
        ),
      );

      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('varian danger memakai warna danger', (tester) async {
      await _pumpButton(
        tester,
        AppButton(
          label: 'Hapus',
          onPressed: () {},
          variant: AppButtonVariant.danger,
        ),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));

      expect(
        button.style?.backgroundColor?.resolve(<WidgetState>{}),
        AppColors.danger,
      );
    });

    testWidgets('state loading menonaktifkan tombol dan menampilkan spinner', (
      tester,
    ) async {
      var taps = 0;

      await _pumpButton(
        tester,
        AppButton(
          label: 'Menyimpan',
          onPressed: () => taps++,
          isLoading: true,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Menyimpan'), findsNothing);

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(taps, 0);
    });

    testWidgets('state disabled tidak memanggil callback', (tester) async {
      await _pumpButton(tester, const AppButton(label: 'Nonaktif'));

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('menampilkan ikon saat diberikan', (tester) async {
      await _pumpButton(
        tester,
        AppButton(
          label: 'Tambah',
          onPressed: () {},
          icon: Icons.add,
          expand: false,
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('Tambah'), findsOneWidget);
    });
  });
}
