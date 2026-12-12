import 'package:get/get.dart';

import '../../../data/repositories/muscle_repository.dart';
import '../controllers/muscle_map_controller.dart';

/// Binding controller Peta Tubuh.
class MuscleMapBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MuscleMapController>(
      () => MuscleMapController(repository: Get.find<MuscleRepository>()),
    );
  }
}
