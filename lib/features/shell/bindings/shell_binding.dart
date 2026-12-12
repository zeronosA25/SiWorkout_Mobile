import 'package:get/get.dart';

import '../../home/bindings/home_binding.dart';
import '../../muscles/bindings/muscle_map_binding.dart';
import '../controllers/shell_controller.dart';

/// Dependency binding untuk app shell.
///
/// Binding controller tab dikomposisikan di sini karena Beranda dan Latihan
/// adalah bagian dari satu route shell.
class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShellController>(() => ShellController());
    HomeBinding().dependencies();
    MuscleMapBinding().dependencies();
  }
}
