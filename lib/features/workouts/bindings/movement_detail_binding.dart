import 'package:get/get.dart';

import '../../../data/models/movement_type.dart';
import '../../../data/repositories/muscle_repository.dart';
import '../../../data/repositories/workout_repository.dart';
import '../controllers/movement_detail_controller.dart';

/// Binding halaman Detail Gerakan.
///
/// Controller diberi tag slug agar penggantian route ke gerakan lain tidak
/// memakai ulang controller dari route lama yang belum selesai di-dispose.
class MovementDetailBinding extends Bindings {
  @override
  void dependencies() {
    final slug = Get.parameters['slug'] ?? '';
    final filter = MovementType.fromJson(Get.parameters['tipe']);

    Get.lazyPut<MovementDetailController>(
      () => MovementDetailController(
        workoutRepository: Get.find<WorkoutRepository>(),
        muscleRepository: Get.find<MuscleRepository>(),
        slug: slug,
        filter: filter,
      ),
      tag: slug,
    );
  }
}
