import 'package:flutter/material.dart';
import 'package:todo_explorer/data/models/user_model.dart';

import '../../core/utils/exports.dart';

class HomeScreen extends GetView<HomeScreenController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todos Explorer'),
        elevation: 0,
        backgroundColor: AppColors.appBaseColor,
        scrolledUnderElevation: 0,
        actions: [
          Obx(() {
            if (!c.isOnline.value) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(Icons.cloud_off, color: Colors.grey),
              );
            }

            if (c.isSynced.value) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(Icons.cloud_done, color: Colors.green),
              );
            } else {
              return IconButton(
                icon: const Icon(Icons.sync, color: Colors.orange),
                onPressed: c.syncData, // 🔄 manual sync
              );
            }
          }),
          Obx(
            () => Switch(
              value: c.searchAsFilter.value,
              onChanged: (val) => c.searchAsFilter.value = val,
            ),
          ),
          PopupMenuButton<SortType>(
            onSelected: (value) => c.sortType.value = value,
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: SortType.titleAsc,
                checked: c.sortType.value == SortType.titleAsc,
                child: const Text("Title A→Z"),
              ),
              CheckedPopupMenuItem(
                value: SortType.titleDesc,
                checked: c.sortType.value == SortType.titleDesc,
                child: const Text("Title Z→A"),
              ),
              CheckedPopupMenuItem(
                value: SortType.completedFirst,
                checked: c.sortType.value == SortType.completedFirst,
                child: const Text("Completed First"),
              ),
              CheckedPopupMenuItem(
                value: SortType.incompleteFirst,
                checked: c.sortType.value == SortType.incompleteFirst,
                child: const Text("Incomplete First"),
              ),
            ],
          ),
        ],
      ),

      body: Stack(
        children: [
          Column(
            children: [
              // 🔍 Search
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: (val) => c.searchQuery.value = val,
                  decoration: const InputDecoration(
                    hintText: "Search todos...",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              // 🎯 Filters
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Obx(
                  () => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _chip("All", TodoFilter.all, c),
                        _chip("Completed", TodoFilter.completed, c),
                        _chip("Pending", TodoFilter.pending, c),
                        _chip("Favorites", TodoFilter.favorites, c),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double maxWidth = constraints.maxWidth;

                    // 📱 Mobile
                    if (maxWidth < 600) {
                      maxWidth = double.infinity;
                    }
                    // 📲 Tablet
                    else if (maxWidth < 900) {
                      maxWidth = 600;
                    }
                    // 💻 Desktop
                    else {
                      maxWidth = 800;
                    }

                    return Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: Obx(() {
                          final list = c.visibleTodos;
                          if (list.isEmpty) {
                            return const Center(child: Text("No todos found"));
                          }

                          return RefreshIndicator(
                            onRefresh: () async {
                              await c.getTodos();
                            },
                            child: ListView.builder(
                              controller: c.scrollController,
                              padding: const EdgeInsets.all(12),
                              itemCount: list.length,
                              itemBuilder: (_, i) {
                                final todo = list[i];
                                final user = c.getUserById(todo.userId);
                                final isMatch =
                                    c.searchQuery.value.isNotEmpty &&
                                    (todo.title ?? '').toLowerCase().contains(
                                      c.searchQuery.value.toLowerCase(),
                                    );

                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  color: isMatch
                                      ? const Color(0xFFFFF9C4)
                                      : Colors.white,
                                  child: ListTile(
                                    leading: Icon(
                                      todo.completed == true
                                          ? Icons.check_circle
                                          : Icons.circle_outlined,
                                      color: todo.completed == true
                                          ? Colors.green
                                          : Colors.grey,
                                    ),

                                    title: Text(
                                      todo.title ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('ID: ${todo.id} • '),

                                        GestureDetector(
                                          onTap: () {
                                            if (user != null) {
                                              _showUserDetails(context, user);
                                            }
                                          },
                                          child: Text(
                                            'User: #${todo.userId} ${user?.name ?? "Unknown"}',
                                            style: const TextStyle(
                                              color: Colors.blue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          todo.completed == true
                                              ? 'Completed'
                                              : 'Pending',
                                          style: TextStyle(
                                            color: todo.completed == true
                                                ? Colors.green
                                                : Colors.orange,
                                          ),
                                        ),

                                        const SizedBox(width: 8),

                                        // ⭐ FAVORITE BUTTON
                                        Obx(() {
                                          final isFav = c.favoriteIds.contains(
                                            todo.id,
                                          );

                                          return IconButton(
                                            icon: AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 300,
                                              ),
                                              child: Icon(
                                                isFav
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                key: ValueKey(isFav),
                                                color: isFav
                                                    ? Colors.red
                                                    : Colors.grey,
                                              ),
                                            ),
                                            onPressed: () =>
                                                c.toggleFavorite(todo.id!),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                );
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
            if (c.isOnline.value) return const SizedBox();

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

      // 📊 Footer
      bottomNavigationBar: Obx(() {
        final visible = c.visibleTodos.length;
        final total = c.todoList.length;

        return BottomAppBar(
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text("Showing $visible of $total todos")],
            ),
          ),
        );
      }),
      floatingActionButton: Obx(() {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: c.showScrollToTop.value
              ? FloatingActionButton(
                  key: const ValueKey("fab"),
                  onPressed: c.scrollToTop,
                  child: const Icon(Icons.arrow_upward),
                )
              : const SizedBox(key: ValueKey("empty")),
        );
      }),
    );
  }

  Widget _chip(String label, TodoFilter type, HomeScreenController c) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: c.selectedFilter.value == type,
        onSelected: (_) => c.selectedFilter.value = type,
      ),
    );
  }

  void _showUserDetails(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(user.name ?? "User Details"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row("Username", user.username),
                _row("Email", user.email),
                _row("Phone", user.phone),
                _row("Website", user.website),

                const SizedBox(height: 8),

                // 📍 Address
                Text(
                  "Address",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text("${user.address?.street}, ${user.address?.city}"),

                const SizedBox(height: 8),

                // 🏢 Company
                Text(
                  "Company",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(user.company?.name ?? ""),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  Widget _row(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        "$title: ${value ?? '-'}",
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}
