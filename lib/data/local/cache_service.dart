import 'package:hive/hive.dart';
import 'package:todo_explorer/data/local/hive_keys.dart';

class CacheService {
  final Box _box = Hive.box('appBox');

  // ---------------- TODOS ----------------
List<Map<String, dynamic>>? getTodos() {
    final data = _box.get(HiveKeys.todos);
    if (data == null) return null;

    return (data as List).map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> saveTodos(List<Map<String, dynamic>> todos) async {
    await _box.put(HiveKeys.todos, todos);
  }

  // ---------------- USERS ----------------
 List<Map<String, dynamic>>? getUsers() {
    final data = _box.get(HiveKeys.users);
    if (data == null) return null;

    return (data as List).map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> saveUsers(List<Map<String, dynamic>> users) async {
    await _box.put(HiveKeys.users, users);
  }

  // ---------------- FAVORITES ----------------
  List<int>? getFavorites() {
    final data = _box.get('favorites');
    if (data == null) return null;

    return List<int>.from(data);
  }

  Future<void> saveFavorites(List<int> ids) async {
    await _box.put('favorites', ids);
  }

  // ---------------- FILTER ----------------
  String? getFilter() => _box.get(HiveKeys.filter);

  Future<void> saveFilter(String value) async {
    await _box.put(HiveKeys.filter, value);
  }

  // ---------------- SORT ----------------
  String? getSort() => _box.get(HiveKeys.sort);

  Future<void> saveSort(String value) async {
    await _box.put(HiveKeys.sort, value);
  }

  // ---------------- TOGGLE ----------------
  bool getSearchToggle() {
    return _box.get(HiveKeys.searchToggle, defaultValue: false);
  }

  Future<void> saveSearchToggle(bool value) async {
    await _box.put(HiveKeys.searchToggle, value);
  }
}
