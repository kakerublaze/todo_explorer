import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:todo_explorer/core/utils/exports.dart';
import 'package:todo_explorer/data/models/user_model.dart';

class HomeScreenController extends GetxController {
  final RestServices restServices = Get.find();

  RxList<UserModel> userList = <UserModel>[].obs;
  RxList<TodoModel> todoList = <TodoModel>[].obs;
  RxSet<int> favoriteIds = <int>{}.obs;
  final ScrollController scrollController = ScrollController();
  RxBool showScrollToTop = false.obs;
  RxBool searchAsFilter = false.obs;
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

  Future<void> getTodos() async {
    final response = await restServices.getResponse(
      uri: ServiceConfiguration.getTodo,
      method: Method.get,
    );

    if (response != '') {
      final List decoded = json.decode(response);
      todoList.assignAll(decoded.map((e) => TodoModel.fromJson(e)).toList());
    }
  }

  Future<void> getUsers() async {
    final response = await restServices.getResponse(
      uri: ServiceConfiguration.getUsers,
      method: Method.get,
    );

    if (response != '') {
      final List decoded = json.decode(response);
      userList.assignAll(decoded.map((e) => UserModel.fromJson(e)).toList());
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

  void saveFavorites() {
    box.put('favorites', favoriteIds.toList());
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
    loadFavorites();
    getTodos();
    getUsers();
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
