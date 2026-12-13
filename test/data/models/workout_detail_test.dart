import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/data/models/workout_detail.dart';

Map<String, dynamic> _fullPayload() {
  return <String, dynamic>{
    'id': 7,
    'title': 'Barbell Bench Press',
    'slug': 'barbell-bench-press',
    'type': 'gym',
    'description': 'Latihan dada dengan barbel.',
    'guide': '<p><strong>Posisi awal</strong></p><ul><li>Berbaring</li></ul>',
    'common_mistakes':
        '<ul><li><strong>❌ Punggung melengkung</strong></li></ul>',
    'video_url': 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    'video_id': 'dQw4w9WgXcQ',
    'image': 'https://cdn.example.com/bench.jpg',
    'muscle_group': <String, dynamic>{
      'id': 2,
      'name': 'Dada',
      'slug': 'dada',
      'description': 'Otot dada.',
    },
    'equipments': <dynamic>[
      <String, dynamic>{'id': 1, 'name': 'Barbell'},
      <String, dynamic>{'id': 2, 'name': 'Bench'},
    ],
  };
}

void main() {
  group('WorkoutDetail.fromJson', () {
    test('membaca seluruh payload lengkap', () {
      final detail = WorkoutDetail.fromJson(_fullPayload());

      expect(detail.id, 7);
      expect(detail.title, 'Barbell Bench Press');
      expect(detail.slug, 'barbell-bench-press');
      expect(detail.type, MovementType.gym);
      expect(detail.description, 'Latihan dada dengan barbel.');
      expect(detail.guideHtml, contains('<strong>Posisi awal</strong>'));
      expect(detail.commonMistakesHtml, contains('❌'));
      expect(detail.videoUrl, contains('dQw4w9WgXcQ'));
      expect(detail.videoId, 'dQw4w9WgXcQ');
      expect(detail.image, 'https://cdn.example.com/bench.jpg');
      expect(detail.muscleGroup?.slug, 'dada');
      expect(detail.equipmentNames, <String>['Barbell', 'Bench']);
    });

    test('field opsional null menjadi null dan daftar kosong', () {
      final detail = WorkoutDetail.fromJson(<String, dynamic>{
        'id': 1,
        'title': 'Push Up',
        'slug': 'push-up',
        'type': 'home',
        'description': null,
        'guide': null,
        'common_mistakes': null,
        'video_url': null,
        'video_id': null,
        'image': null,
        'muscle_group': null,
        'equipments': null,
      });

      expect(detail.description, isNull);
      expect(detail.guideHtml, isNull);
      expect(detail.commonMistakesHtml, isNull);
      expect(detail.videoUrl, isNull);
      expect(detail.videoId, isNull);
      expect(detail.imageUrl, isNull);
      expect(detail.muscleGroup, isNull);
      expect(detail.equipmentNames, isEmpty);
      expect(detail.hasDescription, isFalse);
      expect(detail.hasGuide, isFalse);
      expect(detail.hasCommonMistakes, isFalse);
      expect(detail.hasVideo, isFalse);
      expect(detail.hasImage, isFalse);
    });

    test('string kosong dianggap null', () {
      final payload = _fullPayload()
        ..['description'] = ''
        ..['guide'] = '   '
        ..['common_mistakes'] = ''
        ..['video_id'] = ''
        ..['image'] = '';

      final detail = WorkoutDetail.fromJson(payload);

      expect(detail.description, isNull);
      expect(detail.guideHtml, isNull);
      expect(detail.commonMistakesHtml, isNull);
      expect(detail.videoId, isNull);
      expect(detail.image, isNull);
    });

    test('video_id tidak valid diabaikan', () {
      final payload = _fullPayload()
        ..['video_id'] = 'bukan-id-youtube'
        ..['video_url'] = 'https://youtube.com/watch?v=bukan-id-youtube';

      final detail = WorkoutDetail.fromJson(payload);

      expect(detail.videoId, isNull);
      expect(detail.hasVideo, isFalse);
      expect(detail.videoUrl, isNotNull);
    });

    test('video_id 11 karakter dengan karakter sah diterima', () {
      final payload = _fullPayload()..['video_id'] = 'a_b-c_D1234';

      expect(WorkoutDetail.fromJson(payload).videoId, 'a_b-c_D1234');
    });

    test('video_id 10 atau 12 karakter ditolak', () {
      final shortPayload = _fullPayload()..['video_id'] = 'dQw4w9WgXc';
      final longPayload = _fullPayload()..['video_id'] = 'dQw4w9WgXcQQ';

      expect(WorkoutDetail.fromJson(shortPayload).videoId, isNull);
      expect(WorkoutDetail.fromJson(longPayload).videoId, isNull);
    });

    test('image relatif tidak menghasilkan imageUrl', () {
      final payload = _fullPayload()..['image'] = 'workouts/bench.jpg';

      final detail = WorkoutDetail.fromJson(payload);

      expect(detail.image, 'workouts/bench.jpg');
      expect(detail.imageUrl, isNull);
      expect(detail.hasImage, isFalse);
    });

    test('image dengan skema tidak aman tidak dirender', () {
      final payload = _fullPayload()..['image'] = 'javascript:alert(1)';

      expect(WorkoutDetail.fromJson(payload).imageUrl, isNull);
    });

    test('image http absolut diterima', () {
      final payload = _fullPayload()..['image'] = 'http://example.com/x.png';

      expect(WorkoutDetail.fromJson(payload).imageUrl, isNotNull);
    });

    test('tipe tidak dikenal dipetakan ke unknown', () {
      final payload = _fullPayload()..['type'] = 'outdoor';

      expect(WorkoutDetail.fromJson(payload).type, MovementType.unknown);
    });

    test('equipment tanpa nama valid dilewati', () {
      final payload = _fullPayload()
        ..['equipments'] = <dynamic>[
          <String, dynamic>{'id': 1, 'name': 'Barbell'},
          <String, dynamic>{'id': 2, 'name': '   '},
          <String, dynamic>{'id': 3},
          'bukan objek',
        ];

      final detail = WorkoutDetail.fromJson(payload);

      expect(detail.equipmentNames, <String>['Barbell']);
    });

    test('field wajib hilang melempar FormatException', () {
      final payload = _fullPayload()..remove('title');

      expect(
        () => WorkoutDetail.fromJson(payload),
        throwsA(isA<FormatException>()),
      );
    });

    test('muscle_group tidak valid melempar FormatException', () {
      final payload = _fullPayload()
        ..['muscle_group'] = <String, dynamic>{'name': 'Dada'};

      expect(
        () => WorkoutDetail.fromJson(payload),
        throwsA(isA<FormatException>()),
      );
    });

    test('toJson mempertahankan data penting', () {
      final detail = WorkoutDetail.fromJson(_fullPayload());
      final json = detail.toJson();

      expect(json['slug'], 'barbell-bench-press');
      expect(json['type'], 'gym');
      expect(json['video_id'], 'dQw4w9WgXcQ');
      expect(json['muscle_group'], isA<Map<String, dynamic>>());
      expect(json['equipments'], hasLength(2));
    });
  });
}
