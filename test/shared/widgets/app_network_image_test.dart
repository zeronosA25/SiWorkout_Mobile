import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/core/theme/app_theme.dart';
import 'package:siworkout_mobile/shared/widgets/app_network_image.dart';

void main() {
  testWidgets('URL null menampilkan placeholder', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const SizedBox(
          width: 80,
          height: 80,
          child: AppNetworkImage(url: null),
        ),
      ),
    );

    expect(find.byIcon(Icons.fitness_center), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('path relatif menampilkan placeholder tanpa Image.network', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const SizedBox(
          width: 80,
          height: 80,
          child: AppNetworkImage(url: 'workouts/bench.jpg'),
        ),
      ),
    );

    expect(find.byIcon(Icons.fitness_center), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('URL absolut memakai Image.network', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const SizedBox(
          width: 80,
          height: 80,
          child: AppNetworkImage(url: 'https://example.com/bench.jpg'),
        ),
      ),
    );

    expect(find.byType(Image), findsOneWidget);
    tester.takeException();
  });
}
