import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/shared/widgets/app_empty_state.dart';
import 'package:siworkout_mobile/shared/widgets/app_error_state.dart';
import 'package:siworkout_mobile/shared/widgets/app_loading_state.dart';

Future<void> _pumpState(WidgetTester tester, Widget child) {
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
  group('AppEmptyState', () {
    testWidgets('menampilkan judul, pesan, dan aksi', (tester) async {
      var taps = 0;

      await _pumpState(
        tester,
        AppEmptyState(
          title: 'Belum ada data',
          message: 'Tambahkan data terlebih dahulu.',
          actionLabel: 'Muat ulang',
          onAction: () => taps++,
        ),
      );

      expect(find.text('Belum ada data'), findsOneWidget);
      expect(find.text('Tambahkan data terlebih dahulu.'), findsOneWidget);

      await tester.tap(find.text('Muat ulang'));
      await tester.pump();

      expect(taps, 1);
    });
  });

  group('AppErrorState', () {
    testWidgets('menampilkan error dan memanggil retry', (tester) async {
      var retries = 0;

      await _pumpState(
        tester,
        AppErrorState(
          message: 'Koneksi gagal.',
          onRetry: () => retries++,
        ),
      );

      expect(find.text('Terjadi kesalahan'), findsOneWidget);
      expect(find.text('Koneksi gagal.'), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      await tester.pump();

      expect(retries, 1);
    });
  });

  group('AppLoadingState', () {
    testWidgets('menampilkan indikator dan pesan loading', (tester) async {
      await _pumpState(tester, const AppLoadingState());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Memuat...'), findsOneWidget);
    });
  });
}
