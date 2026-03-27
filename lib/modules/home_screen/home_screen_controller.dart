import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:todo_explorer/core/utils/exports.dart';
import 'package:todo_explorer/data/local_data/hive_keys.dart';
import 'package:todo_explorer/data/models/user_model.dart';

class HomeScreenController extends GetxController {
  final RestServices restServices = Get.find();

  RxList<UserModel> userList = <UserModel>[].obs;
  RxList<TodoModel> todoList = <TodoModel>[].obs;
  RxSet<int> favoriteIds = <int>{}.obs;
  final ScrollController scrollController = ScrollController();
  RxBool showScrollToTop = false.obs;
  RxBool searchAsFilter = false.obs;
  RxBool isOnline = true.obs;
  RxBool isSynced = true.obs;
  late final Connectivity _connectivity;
  final box = Hive.box('appBox');
  // 🔍 Search
  RxString searchQuery = ''.obs;

  // 🎯 Filter
  Rx<TodoFilter> selectedFilter = TodoFilter.all.obs;

  // 🔽 Sort
  Rx<SortType> sortType = SortType.none.obs;

  List<TodoModel> get visibleTodos {
    List<TodoModel> list = List.from(todoList);

    final isSearching = searchQuery.value.isNotEmpty;

    // 🎯 FILTER (always applied)
    if (selectedFilter.value == TodoFilter.completed) {
      list = list.where((e) => e.completed == true).toList();
    } else if (selectedFilter.value == TodoFilter.pending) {
      list = list.where((e) => e.completed == false).toList();
    } else if (selectedFilter.value == TodoFilter.favorites) {
      list = list.where((e) => favoriteIds.contains(e.id)).toList();
    }

    // 🔍 SEARCH LOGIC
    if (searchAsFilter.value && isSearching) {
      // 👉 ONLY show searched items
      list = list
          .where(
            (e) => (e.title ?? '').toLowerCase().contains(
              searchQuery.value.toLowerCase(),
            ),
          )
          .toList();
    }

    // 🔽 SORT
    switch (sortType.value) {
      case SortType.titleAsc:
        list.sort((a, b) => (a.title ?? '').compareTo(b.title ?? ''));
        break;
      case SortType.titleDesc:
        list.sort((a, b) => (b.title ?? '').compareTo(a.title ?? ''));
        break;
      case SortType.completedFirst:
        list.sort(
          (a, b) => (b.completed == true ? 1 : 0).compareTo(
            a.completed == true ? 1 : 0,
          ),
        );
        break;
      case SortType.incompleteFirst:
        list.sort(
          (a, b) => (a.completed == true ? 1 : 0).compareTo(
            b.completed == true ? 1 : 0,
          ),
        );
        break;
      default:
        break;
    }

    return list;
  }

  void initConnectivity() async {
    _connectivity = Connectivity();

    // ✅ Initial check
    final results = await _connectivity.checkConnectivity();
    isOnline.value = results.any((r) => r != ConnectivityResult.none);

    // 🔄 Listen for changes
    _connectivity.onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);

      isOnline.value = online;

      if (online) {
        syncData();
      }
    });
  }

  Future<void> syncData() async {
    if (!isOnline.value) {
      isSynced.value = false;
      return;
    }

    isSynced.value = false;

    try {
      await Future.wait([getTodos(), getUsers()]);

      isSynced.value = true;
    } catch (_) {
      isSynced.value = false;
    }
  }

  Future<void> getTodos() async {
    if (!isOnline.value) {
      debugPrint("🚫 No internet → skipping todos API");
      return;
    }

    try {
      final response = await restServices.getResponse(
        uri: ServiceConfiguration.getTodo,
        method: Method.get,
      );

      if (response != '') {
        final List decoded = json.decode(response);

        final list = decoded.map((e) => TodoModel.fromJson(e)).toList();

        todoList.assignAll(list);

        saveTodos(list); // 💾 cache
      }

      isSynced.value = true;
    } catch (_) {
      isSynced.value = false;
    }
  }

  Future<void> getUsers() async {
    if (!isOnline.value) {
      debugPrint("🚫 No internet → skipping users API");
      return;
    }

    try {
      final response = await restServices.getResponse(
        uri: ServiceConfiguration.getUsers,
        method: Method.get,
      );

      if (response != '') {
        final List decoded = json.decode(response);

        final list = decoded.map((e) => UserModel.fromJson(e)).toList();

        userList.assignAll(list);

        saveUsers(list); // 💾 cache
      }

      isSynced.value = true;
    } catch (_) {
      isSynced.value = false;
    }
  }

  UserModel? getUserById(int? id) {
    try {
      return userList.firstWhere((e) => e.id == id);
    } catch (_) {
      return null; // ✅ safe fallback
    }
  }

  void loadFavorites() {
    final List? stored = box.get('favorites');

    if (stored != null) {
      favoriteIds.addAll(stored.cast<int>());
    }
  }

  void loadTodosFromCache() {
    final List? stored = box.get(HiveKeys.todos);

    if (stored != null) {
      todoList.assignAll(
        stored
            .map((e) => TodoModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    }
  }

  void loadUsersFromCache() {
    final List? stored = box.get(HiveKeys.users);

    if (stored != null) {
    userList.assignAll(
        stored
            .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    }
  }

  void loadToggle() {
    searchAsFilter.value = box.get(HiveKeys.searchToggle, defaultValue: false);
  }

  void loadFilter() {
    final value = box.get(HiveKeys.filter);
    if (value != null) {
      selectedFilter.value = TodoFilter.values.firstWhere(
        (e) => e.name == value,
      );
    }
  }

  void loadSort() {
    final value = box.get(HiveKeys.sort);
    if (value != null) {
      sortType.value = SortType.values.firstWhere((e) => e.name == value);
    }
  }

  void saveSort() {
    box.put(HiveKeys.sort, sortType.value.name);
  }

  void saveFilter() {
    box.put(HiveKeys.filter, selectedFilter.value.name);
  }

  void saveToggle() {
    box.put(HiveKeys.searchToggle, searchAsFilter.value);
  }

  void saveUsers(List<UserModel> list) {
    final encoded = list.map((e) => e.toJson()).toList();
    box.put(HiveKeys.users, encoded);
  }

  void saveFavorites() {
    box.put('favorites', favoriteIds.toList());
  }

  void saveTodos(List<TodoModel> list) {
    final encoded = list.map((e) => e.toJson()).toList();
    box.put(HiveKeys.todos, encoded);
  }

  void toggleFavorite(int id) {
    if (favoriteIds.contains(id)) {
      favoriteIds.remove(id);
    } else {
      favoriteIds.add(id);
    }
    saveFavorites();
  }

  void scrollToTop() {
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  void onInit() {
    super.onInit();
    // 🔥 Load cache first (instant UI)
    loadTodosFromCache();
    loadUsersFromCache();
    loadFavorites();
    loadToggle();
    loadFilter();
    loadSort();

    // 🔄 Then fetch fresh data
    getTodos();
    getUsers();

    // 💾 Auto-save on change
    ever(searchAsFilter, (_) => saveToggle());
    ever(selectedFilter, (_) => saveFilter());
    ever(sortType, (_) => saveSort());

    initConnectivity();
    syncData();

    scrollController.addListener(() {
      if (scrollController.offset > 100) {
        showScrollToTop.value = true;
      } else {
        showScrollToTop.value = false;
      }
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
