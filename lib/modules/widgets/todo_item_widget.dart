import 'package:flutter/material.dart';
import 'package:todo_explorer/core/themes/app_textstyles.dart';
import 'package:todo_explorer/core/utils/exports.dart';
import 'package:todo_explorer/data/models/user_model.dart';

class TodoItemWidget extends StatelessWidget {
  final TodoModel todo;
  final UserModel? user;
  final bool isMatch;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback? onUserTap;

  const TodoItemWidget({
    super.key,
    required this.todo,
    required this.user,
    required this.isMatch,
    required this.isFavorite,
    required this.onFavoriteToggle,
    this.onUserTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = todo.completed == true;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: isMatch ? AppColors.todoMatchedColor : AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.grey.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            child: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              size: 22,
              color: isCompleted ? AppColors.todoCompleted : AppColors.grey,
            ),
          ),
          12.widthBox,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                6.heightBox,
                Row(
                  children: [
                    Text("ID: ${todo.id}", style: AppTextStyles.labelLarge),
                    10.widthBox,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppColors.todoCompleted.withValues(alpha: 0.1)
                            : AppColors.pendingColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isCompleted
                            ? AppConstants.completed
                            : AppConstants.pending,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: isCompleted
                              ? AppColors.todoCompleted
                              : AppColors.pendingColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                6.heightBox,
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 16,
                      color: AppColors.appPrimaryColor,
                    ),
                    4.widthBox,
                    Expanded(
                      child: Text(
                        user?.name ?? AppConstants.unknown,
                        overflow: TextOverflow.ellipsis,
                        style: Get.textTheme.bodySmall?.copyWith(
                          color: AppColors.appPrimaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ).onTap(() {
                  onUserTap;
                }),
              ],
            ),
          ),
          10.widthBox,
          GestureDetector(
            onTap: onFavoriteToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),

              decoration: BoxDecoration(
                color: isFavorite
                    ? Colors.red.withValues(alpha: 0.1)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),

              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(isFavorite),
                  size: 26,
                  color: isFavorite ? Colors.red : AppColors.grey,
                ),
              ),
            ),
          ),
        ],
      ).paddingSymmetric(horizontal: 12, vertical: 10),
    );
  }
}
