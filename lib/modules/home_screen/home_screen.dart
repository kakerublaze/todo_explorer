import 'package:flutter/material.dart';
import 'package:todo_explorer/core/utils/responsive_helper.dart';
import 'package:todo_explorer/modules/home_screen/home_screen_controller.dart';
import 'package:todo_explorer/modules/home_screen/widgets/home_appbar.dart';
import 'package:todo_explorer/modules/home_screen/widgets/home_bottombar.dart';
import 'package:todo_explorer/modules/widgets/filter_chip_widget.dart';
import 'package:todo_explorer/modules/widgets/todo_item_widget.dart';
import 'package:todo_explorer/modules/widgets/user_detail_dialog.dart';

import '../../core/utils/exports.dart';

class HomeScreen extends GetView<HomeScreenController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeAppBar(controller: controller),
      body: Stack(
        children: [
          Column(
            children: [
              // 🔍 Search
              TextField(
                onChanged: (val) => controller.searchQuery.value = val,
                decoration: const InputDecoration(
                  hintText: AppConstants.searchTodo,
                  border: OutlineInputBorder(),
                ),
              ).paddingAll(12),

              // 🎯 Filters
              Obx(
                () => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChipWidget(
                        label: "All",
                        type: TodoFilter.all,
                        selectedType: controller.selectedFilter.value,
                        onSelected: (val) =>
                            controller.selectedFilter.value = val,
                      ),
                      FilterChipWidget(
                        label: "Completed",
                        type: TodoFilter.completed,
                        selectedType: controller.selectedFilter.value,
                        onSelected: (val) =>
                            controller.selectedFilter.value = val,
                      ),
                      FilterChipWidget(
                        label: "Pending",
                        type: TodoFilter.pending,
                        selectedType: controller.selectedFilter.value,
                        onSelected: (val) =>
                            controller.selectedFilter.value = val,
                      ),
                      FilterChipWidget(
                        label: "Favorites",
                        type: TodoFilter.favorites,
                        selectedType: controller.selectedFilter.value,
                        onSelected: (val) =>
                            controller.selectedFilter.value = val,
                      ),
                    ],
                  ).paddingOnly(left: 12),
                ),
              ),
              8.heightBox,
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: getMaxWidth(constraints.maxWidth),
                        ),
                        child: Obx(() {
                          final list = controller.visibleTodos;
                          if (list.isEmpty) {
                            return Center(
                              child: Text(AppConstants.noTodoFound),
                            );
                          }

                          return RefreshIndicator(
                            onRefresh: () => controller.syncData(),
                            child: ListView.builder(
                              controller: controller.scrollController,
                              padding: const EdgeInsets.all(12),
                              itemCount: list.length,
                              itemBuilder: (_, i) {
                                final todo = list[i];
                                final user = controller.getUserById(
                                  todo.userId,
                                );
                                return Obx(() {
                                  return TodoItemWidget(
                                    todo: todo,
                                    user: user,
                                    isMatch: controller.isSearchMatch(todo),
                                    isFavorite: controller.favoriteIds.contains(
                                      todo.id,
                                    ),
                                    onFavoriteToggle: () {
                                      controller.toggleFavorite(todo.id!);
                                    },
                                    onUserTap: () {
                                      if (user != null) {
                                        Get.dialog(
                                          UserDetailsDialog(user: user),
                                          barrierColor: Colors.black.withValues(
                                            alpha: 0.7,
                                          ),
                                        );
                                      }
                                    },
                                  );
                                });
                              },
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Obx(() {
            if (controller.isOnline.value) return const SizedBox();

            return Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.red,
                padding: const EdgeInsets.all(8),
                child: const SafeArea(
                  child: Text(
                    "No Internet Connection",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: HomeBottomBar(controller: controller),
    );
  }
}
