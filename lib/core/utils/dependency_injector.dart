import 'exports.dart';

class DependencyInjector {
  static Future<void> init() async {
    Get.lazyPut<RestServices>(() => RestServices(), fenix: true);
  }
}
