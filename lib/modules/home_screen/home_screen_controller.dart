import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:todo_explorer/core/utils/exports.dart';
import 'package:todo_explorer/data/local/cache_service.dart';
import 'package:todo_explorer/data/models/user_model.dart';
import 'package:todo_explorer/data/services/rest_services.dart';

class HomeScreenController extends GetxController {
  final RestServices restServices = Get.find();
  final CacheService cacheService = Get.find();
  late final Connectivity _connectivity;

  RxList<UserModel> userList = <UserModel>[].obs;
  RxList<TodoModel> todoList = <TodoModel>[].obs;
  RxSet<int> favoriteIds = <int>{}.obs;
  final ScrollController scrollController = ScrollController();

  RxBool showScrollToTop = false.obs;
  RxBool searchAsFilter = false.obs;
  RxBool isOnline = true.obs;
  RxBool isSynced = true.obs;

  RxString searchQuery = ''.obs;
  Rx<TodoFilter> selectedFilter = TodoFilter.all.obs;
  Rx<SortType> sortType = SortType.none.obs;

  // Logic

  List<TodoModel> get visibleTodos {
    List<TodoModel> list = List.from(todoList);

    switch (selectedFilter.value) {
      case TodoFilter.completed:
        list = list.where((e) => e.completed == true).toList();
        break;
      case TodoFilter.pending:
        list = list.where((e) => e.completed == false).toList();
        break;
      case TodoFilter.favorites:
        list = list.where((e) => favoriteIds.contains(e.id)).toList();
        break;
      default:
        break;
    }

    if (searchAsFilter.value && searchQuery.value.isNotEmpty) {
      list = list
          .where(
            (e) => (e.title ?? '').toLowerCase().contains(
              searchQuery.value.toLowerCase(),
            ),
          )
          .toList();
    }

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

  bool isSearchMatch(TodoModel todo) =>
      searchQuery.value.isNotEmpty &&
      (todo.title ?? '').toLowerCase().contains(
        searchQuery.value.toLowerCase(),
      );

  UserModel? getUserById(int? id) {
    try {
      return userList.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // Cache

  void loadFromCache() {
    final todos = cacheService.getTodos();
    if (todos != null) {
      todoList.assignAll(
        todos
            .map((e) => TodoModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    }

    final users = cacheService.getUsers();
    if (users != null) {
      userList.assignAll(
        users
            .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
    }

    final favorites = cacheService.getFavorites();
    if (favorites != null) favoriteIds.addAll(favorites);

    searchAsFilter.value = cacheService.getSearchToggle();

    final filter = cacheService.getFilter();
    if (filter != null) {
      selectedFilter.value = TodoFilter.values.firstWhere(
        (e) => e.name == filter,
      );
    }

    final sort = cacheService.getSort();
    if (sort != null) {
      sortType.value = SortType.values.firstWhere((e) => e.name == sort);
    }
  }

  void toggleFavorite(int id) {
    favoriteIds.contains(id) ? favoriteIds.remove(id) : favoriteIds.add(id);
    cacheService.saveFavorites(favoriteIds.toList());
  }

  // Network

  void initConnectivity() async {
    _connectivity = Connectivity();

    final results = await _connectivity.checkConnectivity();
    isOnline.value = results.any((r) => r != ConnectivityResult.none);

    _connectivity.onConnectivityChanged.listen((results) {
      isOnline.value = results.any((r) => r != ConnectivityResult.none);
      if (isOnline.value) syncData();
    });
  }

  Future<void> syncData() async {
    if (!isOnline.value) {
      isSynced.value = false;
      return;
    }

    isSynced.value = false;
    try {
      await Future.wait([_fetchTodos(), _fetchUsers()]);
      isSynced.value = true;
    } catch (_) {
      isSynced.value = false;
    }
  }

  Future<void> _fetchTodos() async {
    if (!isOnline.value) return;
    try {
      final response = await restServices.getResponse(
        uri: ServiceConfiguration.getTodo,
        method: Method.get,
      );
      if (response != '') {
        final list = (json.decode(response) as List)
            .map((e) => TodoModel.fromJson(e))
            .toList();
        todoList.assignAll(list);
        cacheService.saveTodos(list.map((e) => e.toJson()).toList());
      }
    } catch (_) {
      isSynced.value = false;
    }
  }

  Future<void> _fetchUsers() async {
    if (!isOnline.value) return;
    try {
      final response = await restServices.getResponse(
        uri: ServiceConfiguration.getUsers,
        method: Method.get,
      );
      if (response != '') {
        final list = (json.decode(response) as List)
            .map((e) => UserModel.fromJson(e))
            .toList();
        userList.assignAll(list);
        cacheService.saveUsers(list.map((e) => e.toJson()).toList());
      }
    } catch (_) {
      isSynced.value = false;
    }
  }

  // Scroll

  void scrollToTop() => scrollController.animateTo(
    0,
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeInOut,
  );

  // Lifecycle

  @override
  void onInit() {
    super.onInit();
    loadFromCache();
    syncData();
    initConnectivity();

    ever(
      searchAsFilter,
      (_) => cacheService.saveSearchToggle(searchAsFilter.value),
    );
    ever(
      selectedFilter,
      (_) => cacheService.saveFilter(selectedFilter.value.name),
    );
    ever(sortType, (_) => cacheService.saveSort(sortType.value.name));

    scrollController.addListener(
      () => showScrollToTop.value = scrollController.offset > 100,
    );
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
