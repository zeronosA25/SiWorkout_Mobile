import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/shared/widgets/app_rich_content.dart';

Future<void> _pumpHtml(WidgetTester tester, String html) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: SingleChildScrollView(
          child: AppRichContent(html: html),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('merender paragraf dan penekanan teks', (tester) async {
    await _pumpHtml(
      tester,
      '<p><strong><em>Tebal miring</em></strong> dan biasa</p>',
    );

    expect(find.textContaining('Tebal miring', findRichText: true),
        findsOneWidget);
    expect(
        find.textContaining('dan biasa', findRichText: true), findsOneWidget);
    expect(find.byType(Html), findsOneWidget);
  });

  testWidgets('script dibuang dan teks sekitar tetap tampil', (tester) async {
    await _pumpHtml(
      tester,
      "<script>alert('xss')</script><p>Aman</p>",
    );

    expect(find.textContaining('Aman', findRichText: true), findsOneWidget);
    expect(find.textContaining('alert', findRichText: true), findsNothing);
  });

  testWidgets('style dibuang sehingga konten tidak tersembunyi', (
    tester,
  ) async {
    await _pumpHtml(
      tester,
      '<style>p { display: none; }</style><p>Terlihat</p>',
    );

    expect(find.textContaining('Terlihat', findRichText: true), findsOneWidget);
    expect(find.textContaining('display', findRichText: true), findsNothing);
  });

  testWidgets('tautan tetap berupa teks dan tidak membuka apa pun', (
    tester,
  ) async {
    await _pumpHtml(
      tester,
      '<p><a href="https://example.com">Klik saya</a></p>',
    );

    final link = find.textContaining('Klik saya', findRichText: true);
    expect(link, findsOneWidget);

    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(
        find.textContaining('Klik saya', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('javascript: pada href tidak dieksekusi', (tester) async {
    await _pumpHtml(
      tester,
      '<p><a href="javascript:alert(1)">Klik</a></p>',
    );

    await tester.tap(find.textContaining('Klik', findRichText: true));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('img dari konten tidak dirender', (tester) async {
    await _pumpHtml(
      tester,
      '<p>Teks</p><img src="https://example.com/x.png" onerror="alert(1)">',
    );

    expect(find.byType(Image), findsNothing);
    expect(find.textContaining('Teks', findRichText: true), findsOneWidget);
  });

  testWidgets('iframe dan video tidak membuat platform view', (tester) async {
    await _pumpHtml(
      tester,
      '<p>Aman</p><iframe src="https://example.com"></iframe>'
      '<video src="https://example.com/x.mp4"></video>',
    );

    expect(find.byType(HtmlElementView), findsNothing);
    expect(find.textContaining('Aman', findRichText: true), findsOneWidget);
  });

  testWidgets('tag bersarang dirender berlapis', (tester) async {
    await _pumpHtml(
      tester,
      '<p><strong><em><u>Berlapis</u></em></strong></p>',
    );

    expect(find.textContaining('Berlapis', findRichText: true), findsOneWidget);
  });

  testWidgets('tag tak dikenal diabaikan tanpa crash', (tester) async {
    await _pumpHtml(
      tester,
      '<p>Sebelum</p><custom-tag>tidak tampil</custom-tag><p>Sesudah</p>',
    );

    expect(find.textContaining('Sebelum', findRichText: true), findsOneWidget);
    expect(find.textContaining('Sesudah', findRichText: true), findsOneWidget);
    expect(
        find.textContaining('tidak tampil', findRichText: true), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('entity HTML didekode', (tester) async {
    await _pumpHtml(tester, '<p>A &amp; B &lt; C</p>');

    expect(
        find.textContaining('A & B < C', findRichText: true), findsOneWidget);
  });

  testWidgets('list, bold, dan emoji salah tetap tampil', (tester) async {
    await _pumpHtml(
      tester,
      '<ul><li><strong>❌ Salah</strong> — penjelasan</li></ul>',
    );

    expect(find.textContaining('❌ Salah', findRichText: true), findsOneWidget);
    expect(
        find.textContaining('penjelasan', findRichText: true), findsOneWidget);
  });

  testWidgets('html kosong menghasilkan widget kosong', (tester) async {
    await _pumpHtml(tester, '   ');

    expect(find.byType(Html), findsNothing);
    expect(find.byType(SizedBox), findsOneWidget);
  });

  testWidgets('heading dan blockquote dirender', (tester) async {
    await _pumpHtml(
      tester,
      '<h2>Judul</h2><blockquote>Kutipan</blockquote><pre>kode</pre>',
    );

    expect(find.textContaining('Judul', findRichText: true), findsOneWidget);
    expect(find.textContaining('Kutipan', findRichText: true), findsOneWidget);
    expect(find.textContaining('kode', findRichText: true), findsOneWidget);
  });
}
