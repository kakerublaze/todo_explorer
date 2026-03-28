import 'package:todo_explorer/data/local/cache_service.dart';
import 'package:todo_explorer/data/services/rest_services.dart';

import 'exports.dart';

class DependencyInjector {
  static Future<void> init() async {
    Get.lazyPut<RestServices>(() => RestServices(), fenix: true);
    Get.lazyPut<CacheService>(() => CacheService());
  }
}
