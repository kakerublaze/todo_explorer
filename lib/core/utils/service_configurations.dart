

import 'package:todo_explorer/core/utils/exports.dart';

class ServiceConfiguration {
  // --> Base URL
  static String baseUrl = dotenv.env['baseUrl'] ?? '';
  // --> Airing Schedule API's
  static const String getTodo = 'todos';
  // --> Popular Anime API's
  static const String getUsers = 'users';
}
