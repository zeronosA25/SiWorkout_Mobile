import 'package:get/get.dart';

/// State tab pada app shell.
class ShellController extends GetxController {
  static const int tabCount = 4;

  final RxInt _currentIndex = 0.obs;

  int get currentIndex => _currentIndex.value;

  void selectTab(int index) {
    if (index < 0 || index >= tabCount || index == _currentIndex.value) {
      return;
    }
    _currentIndex.value = index;
  }
}
