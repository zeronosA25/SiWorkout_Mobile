import 'package:flutter/material.dart';

/// Placeholder halaman masuk.
///
/// Autentikasi nyata (Laravel Sanctum) diimplementasikan pada Sprint 6.
class LoginPlaceholderScreen extends StatelessWidget {
  const LoginPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 16),
              Text('Masuk', style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Halaman masuk akan diimplementasikan pada Sprint 6.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
