import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/data/models/movement_summary.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';

void main() {
  test('MovementSummary mem-parse field workouts aktual', () {
    final movement = MovementSummary.fromJson(<String, dynamic>{
      'id': 1,
      'title': 'Barbell Bench Press',
      'slug': 'barbell-bench-press',
      'type': 'gym',
      'description': 'Gerakan dasar',
      'image': 'workouts/bench.jpg',
    });

    expect(movement.id, 1);
    expect(movement.title, 'Barbell Bench Press');
    expect(movement.slug, 'barbell-bench-press');
    expect(movement.type, MovementType.gym);
    expect(movement.description, 'Gerakan dasar');
    expect(movement.image, 'workouts/bench.jpg');
  });

  test('path gambar relatif tidak dipakai sebagai URL', () {
    const movement = MovementSummary(
      id: 1,
      title: 'Push Up',
      slug: 'push-up',
      type: MovementType.home,
      image: 'workouts/push-up.jpg',
    );

    expect(movement.imageUrl, isNull);
  });

  test('URL gambar absolut http/https dipakai apa adanya', () {
    const movement = MovementSummary(
      id: 1,
      title: 'Push Up',
      slug: 'push-up',
      type: MovementType.home,
      image: 'https://example.com/push-up.jpg',
    );

    expect(movement.imageUrl, 'https://example.com/push-up.jpg');
  });

  test('gambar null tidak menghasilkan URL', () {
    const movement = MovementSummary(
      id: 1,
      title: 'Push Up',
      slug: 'push-up',
      type: MovementType.home,
    );

    expect(movement.imageUrl, isNull);
  });

  test('tipe tidak dikenal dipetakan ke unknown', () {
    final movement = MovementSummary.fromJson(<String, dynamic>{
      'id': 1,
      'title': 'Gerakan Baru',
      'slug': 'gerakan-baru',
      'type': 'both',
    });

    expect(movement.type, MovementType.unknown);
  });

  test('field wajib yang hilang melempar FormatException', () {
    expect(
      () => MovementSummary.fromJson(<String, dynamic>{
        'id': 1,
        'slug': 'push-up',
        'type': 'home',
      }),
      throwsFormatException,
    );
  });
}
