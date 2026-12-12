import 'package:get/get.dart';

import '../../../data/repositories/muscle_repository.dart';
import '../controllers/movement_list_controller.dart';

/// Binding controller daftar gerakan untuk route `/latihan/gerakan/:slug`.
class MovementListBinding extends Bindings {
  @override
  void dependencies() {
    final slug = Get.parameters['slug'] ?? '';
    Get.lazyPut<MovementListController>(
      () => MovementListController(
        repository: Get.find<MuscleRepository>(),
        slug: slug,
      ),
    );
  }
}
