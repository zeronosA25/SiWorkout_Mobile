import 'package:get/get.dart';

import '../../../data/repositories/catalog_repository.dart';
import '../controllers/home_controller.dart';

/// Binding controller Beranda.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(repository: Get.find<CatalogRepository>()),
    );
  }
}
