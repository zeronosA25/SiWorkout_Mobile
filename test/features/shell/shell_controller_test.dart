import 'package:flutter_test/flutter_test.dart';
import 'package:siworkout_mobile/features/shell/controllers/shell_controller.dart';

void main() {
  group('ShellController', () {
    test('indeks awal adalah Beranda', () {
      final controller = ShellController();

      expect(controller.currentIndex, 0);
    });

    test('selectTab mengubah indeks yang valid', () {
      final controller = ShellController();

      controller.selectTab(2);

      expect(controller.currentIndex, 2);
    });

    test('selectTab mengabaikan indeks di luar batas', () {
      final controller = ShellController();

      controller.selectTab(-1);
      controller.selectTab(ShellController.tabCount);

      expect(controller.currentIndex, 0);
    });
  });
}
