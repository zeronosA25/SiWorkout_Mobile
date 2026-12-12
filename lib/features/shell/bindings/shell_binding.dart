import 'package:get/get.dart';

import '../controllers/shell_controller.dart';

/// Dependency binding untuk app shell.
class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShellController>(() => ShellController());
  }
}
