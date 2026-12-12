import 'package:get/get.dart';
import 'package:siworkout_mobile/data/models/movement_summary.dart';
import 'package:siworkout_mobile/data/models/movement_type.dart';
import 'package:siworkout_mobile/data/models/muscle.dart';
import 'package:siworkout_mobile/data/models/muscle_detail.dart';
import 'package:siworkout_mobile/data/models/schedule_summary.dart';
import 'package:siworkout_mobile/data/repositories/catalog_repository.dart';
import 'package:siworkout_mobile/data/repositories/muscle_repository.dart';

import 'fake_muscle_remote_provider.dart';
import 'fake_schedule_remote_provider.dart';

/// Data katalog contoh: 4 otot dan 7 gerakan (bukan asumsi 6 otot).
final List<Muscle> sampleMuscles = <Muscle>[
  const Muscle(id: 1, name: 'Bahu', slug: 'bahu'),
  const Muscle(id: 2, name: 'Dada', slug: 'dada'),
  const Muscle(id: 3, name: 'Leher', slug: 'leher'),
  const Muscle(id: 4, name: 'Punggung', slug: 'punggung'),
];

final Map<String, MuscleDetail> sampleDetails = <String, MuscleDetail>{
  'dada': const MuscleDetail(
    muscle: Muscle(id: 2, name: 'Dada', slug: 'dada'),
    workouts: <MovementSummary>[
      MovementSummary(
        id: 1,
        title: 'Barbell Bench Press',
        slug: 'barbell-bench-press',
        type: MovementType.gym,
        image: 'https://example.com/bench.jpg',
      ),
      MovementSummary(
        id: 2,
        title: 'Push Up',
        slug: 'push-up',
        type: MovementType.home,
        image: 'workouts/push-up.jpg',
      ),
      MovementSummary(
        id: 3,
        title: 'Cable Fly',
        slug: 'cable-fly',
        type: MovementType.gym,
      ),
    ],
  ),
  'bahu': const MuscleDetail(
    muscle: Muscle(id: 1, name: 'Bahu', slug: 'bahu'),
    workouts: <MovementSummary>[
      MovementSummary(
        id: 4,
        title: 'Shoulder Press',
        slug: 'shoulder-press',
        type: MovementType.gym,
      ),
      MovementSummary(
        id: 5,
        title: 'Lateral Raise',
        slug: 'lateral-raise',
        type: MovementType.home,
      ),
    ],
  ),
  'leher': const MuscleDetail(
    muscle: Muscle(id: 3, name: 'Leher', slug: 'leher'),
    workouts: <MovementSummary>[
      MovementSummary(
        id: 6,
        title: 'Neck Curl',
        slug: 'neck-curl',
        type: MovementType.gym,
      ),
    ],
  ),
  'punggung': const MuscleDetail(
    muscle: Muscle(id: 4, name: 'Punggung', slug: 'punggung'),
    workouts: <MovementSummary>[
      MovementSummary(
        id: 7,
        title: 'Pull Up',
        slug: 'pull-up',
        type: MovementType.home,
      ),
    ],
  ),
};

final List<ScheduleSummary> sampleSchedules = <ScheduleSummary>[
  const ScheduleSummary(
    id: 1,
    name: 'Full Body 3 Hari',
    slug: 'full-body-3-hari',
    daysPerWeek: 3,
  ),
  const ScheduleSummary(
    id: 2,
    name: 'Upper Lower',
    slug: 'upper-lower',
    daysPerWeek: 4,
  ),
];

/// Harness yang mendaftarkan repository katalog ke GetX.
class CatalogTestHarness {
  CatalogTestHarness({
    FakeMuscleRemoteProvider? muscleProvider,
    FakeScheduleRemoteProvider? scheduleProvider,
  })  : muscleProvider = muscleProvider ??
            FakeMuscleRemoteProvider(
              muscles: sampleMuscles,
              details: sampleDetails,
            ),
        scheduleProvider = scheduleProvider ??
            FakeScheduleRemoteProvider(schedules: sampleSchedules) {
    muscleRepository = MuscleRepository(remote: this.muscleProvider);
    catalogRepository = CatalogRepository(
      muscleRepository: muscleRepository,
      scheduleRemoteProvider: this.scheduleProvider,
    );
  }

  final FakeMuscleRemoteProvider muscleProvider;
  final FakeScheduleRemoteProvider scheduleProvider;
  late final MuscleRepository muscleRepository;
  late final CatalogRepository catalogRepository;

  void register() {
    Get.put<MuscleRepository>(muscleRepository, permanent: true);
    Get.put<CatalogRepository>(catalogRepository, permanent: true);
  }
}
