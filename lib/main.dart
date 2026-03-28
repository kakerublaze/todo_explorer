import 'package:flutter/material.dart';
import 'package:todo_explorer/core/themes/app_theme.dart';
import 'package:todo_explorer/core/utils/exports.dart';
import 'package:todo_explorer/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DependencyInjector.init();
  await dotenv.load(fileName: "lib/.env");
  await Hive.initFlutter();
  await Hive.openBox('appBox');
  runApp(
    const MyApp().onTap(() {
      FocusManager.instance.primaryFocus?.unfocus();
    }),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      initialRoute: AppPages.initialRoute,
      getPages: AppPages.routes,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.0)),
          child: child!,
        );
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
