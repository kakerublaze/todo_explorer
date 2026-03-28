import 'package:todo_explorer/core/utils/exports.dart';
import 'package:todo_explorer/modules/home_screen/home_screen_controller.dart';

class HomeScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeScreenController>(() => HomeScreenController());
  }
}
