import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/shared/widgets/app_text_field.dart';

Future<void> _pumpField(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('AppTextField', () {
    testWidgets('menampilkan label, hint, dan prefix icon', (tester) async {
      await _pumpField(
        tester,
        const AppTextField(
          label: 'Email',
          hintText: 'nama@email.com',
          prefixIcon: Icons.email_outlined,
        ),
      );

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('nama@email.com'), findsOneWidget);
      expect(find.byIcon(Icons.email_outlined), findsOneWidget);
    });

    testWidgets('validasi form menampilkan pesan error', (tester) async {
      final formKey = GlobalKey<FormState>();

      await _pumpField(
        tester,
        Form(
          key: formKey,
          child: AppTextField(
            label: 'Email',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Wajib diisi';
              }
              return null;
            },
          ),
        ),
      );

      expect(formKey.currentState?.validate(), isFalse);
      await tester.pump();

      expect(find.text('Wajib diisi'), findsOneWidget);
    });

    testWidgets('toggle kata sandi mengubah obscureText', (tester) async {
      await _pumpField(
        tester,
        const AppTextField(
          label: 'Kata sandi',
          obscureText: true,
        ),
      );

      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse,
      );
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('menampilkan error eksternal', (tester) async {
      await _pumpField(
        tester,
        const AppTextField(
          label: 'Email',
          errorText: 'Email tidak valid',
        ),
      );

      expect(find.text('Email tidak valid'), findsOneWidget);
    });
  });
}
