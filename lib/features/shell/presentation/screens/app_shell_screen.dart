import 'package:flutter/material.dart';

/// App shell sementara untuk Sprint 1.
///
/// Bukan desain final; design system dan layar fitur dibuat pada Sprint 2–5.
class AppShellScreen extends StatelessWidget {
  const AppShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('SiWorkout')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.fitness_center, size: 48),
              const SizedBox(height: 16),
              Text('SiWorkout', style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Fondasi aplikasi siap. Layar fitur akan ditambahkan pada '
                'sprint berikutnya.',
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
