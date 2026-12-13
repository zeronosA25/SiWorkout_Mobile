import 'package:get/get.dart';
import 'package:siworkout_mobile/data/models/movement_summary.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/data/models/muscle.dart';
import 'package:siworkout_mobile/data/models/muscle_detail.dart';
import 'package:siworkout_mobile/data/models/workout_detail.dart';
import 'package:siworkout_mobile/data/repositories/muscle_repository.dart';
import 'package:siworkout_mobile/data/repositories/workout_repository.dart';

import 'catalog_test_data.dart';
import 'fake_muscle_remote_provider.dart';
import 'fake_workout_remote_provider.dart';

/// Detail gerakan contoh dengan HTML seperti data seeder Laravel.
const WorkoutDetail sampleWorkoutDetail = WorkoutDetail(
  id: 1,
  title: 'Barbell Bench Press',
  slug: 'barbell-bench-press',
  type: MovementType.gym,
  description: 'Latihan untuk membangun otot dada menggunakan barbel.',
  guideHtml: '<p><strong>1. Posisi Awal</strong></p>'
      '<ul><li><strong>Berbaring</strong> di bangku datar</li>'
      '<li>Pegang barbel selebar bahu</li></ul>'
      '<p><strong>2. Gerakan</strong></p>'
      '<ul><li>Turunkan bar ke dada</li><li>Dorong kembali ke atas</li></ul>',
  commonMistakesHtml: '<ul>'
      '<li><strong>❌ Punggung tidak menempel di bench</strong> — '
      'stabilkan kaki dan bahu</li>'
      '<li><strong>❌ Turunkan terlalu cepat</strong> — kontrol tempo</li>'
      '</ul>',
  videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
  videoId: 'dQw4w9WgXcQ',
  image: 'workouts/barbell-bench-press.jpg',
  muscleGroup: Muscle(id: 2, name: 'Dada', slug: 'dada'),
  equipmentNames: <String>['Barbell', 'Bench'],
);

const WorkoutDetail sampleCableFlyDetail = WorkoutDetail(
  id: 3,
  title: 'Cable Fly',
  slug: 'cable-fly',
  type: MovementType.gym,
  description: 'Latihan isolasi otot dada dengan kabel.',
  guideHtml:
      '<p><strong>1. Posisi Awal</strong></p><ul><li>Berdiri di tengah</li></ul>',
  commonMistakesHtml: '<ul><li><strong>❌ Memakai momentum</strong> — '
      'gerakkan perlahan</li></ul>',
  image: 'workouts/cable-fly.jpg',
  muscleGroup: Muscle(id: 2, name: 'Dada', slug: 'dada'),
);

const WorkoutDetail samplePushUpDetail = WorkoutDetail(
  id: 2,
  title: 'Push Up',
  slug: 'push-up',
  type: MovementType.home,
  description: 'Latihan tubuh bagian atas tanpa alat.',
  guideHtml:
      '<p><strong>1. Posisi Awal</strong></p><ul><li>Posisi plank</li></ul>',
  commonMistakesHtml:
      '<ul><li><strong>❌ Pinggul turun</strong> — jaga tubuh lurus</li></ul>',
  muscleGroup: Muscle(id: 2, name: 'Dada', slug: 'dada'),
);

const WorkoutDetail sampleMinimalDetail = WorkoutDetail(
  id: 9,
  title: 'Gerakan Minimal',
  slug: 'minimal',
  type: MovementType.home,
  description: 'Hanya berisi deskripsi.',
  muscleGroup: Muscle(id: 2, name: 'Dada', slug: 'dada'),
);

const WorkoutDetail samplePosterDetail = WorkoutDetail(
  id: 12,
  title: 'Gerakan Poster',
  slug: 'poster',
  type: MovementType.home,
  description: 'Memiliki poster tanpa video.',
  image: 'https://example.com/poster.jpg',
  muscleGroup: Muscle(id: 2, name: 'Dada', slug: 'dada'),
);

const WorkoutDetail sampleEmptyDetail = WorkoutDetail(
  id: 10,
  title: 'Gerakan Kosong',
  slug: 'kosong',
  type: MovementType.home,
  muscleGroup: Muscle(id: 2, name: 'Dada', slug: 'dada'),
);

const WorkoutDetail sampleNoMuscleDetail = WorkoutDetail(
  id: 11,
  title: 'Gerakan Tanpa Otot',
  slug: 'tanpa-otot',
  type: MovementType.home,
);

const Map<String, WorkoutDetail> sampleWorkoutDetails = <String, WorkoutDetail>{
  'barbell-bench-press': sampleWorkoutDetail,
  'cable-fly': sampleCableFlyDetail,
  'push-up': samplePushUpDetail,
};

final Map<String, WorkoutDetail> sampleWorkoutDetailsWithExtras =
    <String, WorkoutDetail>{
  ...sampleWorkoutDetails,
  'minimal': sampleMinimalDetail,
  'poster': samplePosterDetail,
  'kosong': sampleEmptyDetail,
  'tanpa-otot': sampleNoMuscleDetail,
};

/// Sibling contoh untuk otot dada, sesuai urutan endpoint detail otot.
final MuscleDetail sampleDadaDetailWithFixtures = MuscleDetail(
  muscle: const Muscle(id: 2, name: 'Dada', slug: 'dada'),
  workouts: <MovementSummary>[
    sampleWorkoutDetail.toSummary(),
    samplePushUpDetail.toSummary(),
    sampleCableFlyDetail.toSummary(),
  ],
);

extension WorkoutDetailTestSummary on WorkoutDetail {
  MovementSummary toSummary() {
    return MovementSummary(
      id: id,
      title: title,
      slug: slug,
      type: type,
      description: description,
      image: image,
    );
  }
}

/// Harness repository untuk pengujian Detail Gerakan.
class WorkoutTestHarness {
  WorkoutTestHarness({
    FakeWorkoutRemoteProvider? workoutProvider,
    FakeMuscleRemoteProvider? muscleProvider,
  })  : workoutProvider = workoutProvider ??
            FakeWorkoutRemoteProvider(details: sampleWorkoutDetailsWithExtras),
        muscleProvider = muscleProvider ??
            FakeMuscleRemoteProvider(
              muscles: sampleMuscles,
              details: <String, MuscleDetail>{
                ...sampleDetails,
                'dada': sampleDadaDetailWithFixtures,
              },
            ) {
    workoutRepository = WorkoutRepository(remote: this.workoutProvider);
    muscleRepository = MuscleRepository(remote: this.muscleProvider);
  }

  final FakeWorkoutRemoteProvider workoutProvider;
  final FakeMuscleRemoteProvider muscleProvider;
  late final WorkoutRepository workoutRepository;
  late final MuscleRepository muscleRepository;

  void register() {
    Get.put<WorkoutRepository>(workoutRepository, permanent: true);
    Get.put<MuscleRepository>(muscleRepository, permanent: true);
  }
}
