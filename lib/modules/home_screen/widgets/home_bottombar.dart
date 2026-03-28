import 'package:flutter/material.dart';
import 'package:todo_explorer/core/themes/app_textstyles.dart';
import 'package:todo_explorer/modules/home_screen/home_screen_controller.dart';

import '../../../core/utils/exports.dart';

class HomeBottomBar extends StatelessWidget {
  final HomeScreenController controller;

  const HomeBottomBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final visible = controller.visibleTodos.length;
      final total = controller.todoList.length;
      final showScroll = controller.showScrollToTop.value;

      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border(
              top: BorderSide(
                color: AppColors.grey.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
          ),
          child: BottomAppBar(
            elevation: 0,
            color: Colors.transparent,
            child: SizedBox(
              height: 60,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoText(visible, total),
                    _buildScrollButton(showScroll),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildInfoText(int visible, int total) {
    return Text(
      "Showing $visible of $total todos",
      style: AppTextStyles.bodyMedium,
    );
  }

  Widget _buildScrollButton(bool show) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: show
          ? Container(
              key: const ValueKey('scroll_btn'),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.grey.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(Icons.arrow_upward, color: AppColors.black, size: 20),
            ).onTap(controller.scrollToTop)
          : const SizedBox(key: ValueKey('empty')),
    );
  }
}
