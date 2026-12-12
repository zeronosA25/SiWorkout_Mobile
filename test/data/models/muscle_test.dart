import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/data/models/muscle.dart';

void main() {
  test('Muscle mem-parse field aktual /api/muscles', () {
    final muscle = Muscle.fromJson(<String, dynamic>{
      'id': 1,
      'name': 'Dada',
      'slug': 'dada',
      'description': 'Otot pectoralis',
    });

    expect(muscle.id, 1);
    expect(muscle.name, 'Dada');
    expect(muscle.slug, 'dada');
    expect(muscle.description, 'Otot pectoralis');
  });

  test('description null tetap valid', () {
    final muscle = Muscle.fromJson(<String, dynamic>{
      'id': 2,
      'name': 'Bahu',
      'slug': 'bahu',
      'description': null,
    });

    expect(muscle.description, isNull);
  });

  test('field wajib yang hilang melempar FormatException', () {
    expect(
      () => Muscle.fromJson(<String, dynamic>{'name': 'Dada', 'slug': 'dada'}),
      throwsFormatException,
    );
  });

  test('toJson memakai nama field API', () {
    const muscle = Muscle(id: 1, name: 'Dada', slug: 'dada');

    expect(muscle.toJson(), <String, dynamic>{
      'id': 1,
      'name': 'Dada',
      'slug': 'dada',
      'description': null,
    });
  });
}
