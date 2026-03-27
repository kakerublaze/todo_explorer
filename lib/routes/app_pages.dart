import 'package:todo_explorer/modules/home_screen/home_screen.dart';
import 'package:todo_explorer/modules/home_screen/home_screen_binding.dart';

import '../core/utils/exports.dart';

part 'app_routes.dart';

class AppPages {
  static const initialRoute = Routes.homeScreen;

  static final routes = [
    GetPage(
      name: Routes.homeScreen,
      page: () => const HomeScreen(),
      binding: HomeScreenBinding(),
    ),
  ];
}
