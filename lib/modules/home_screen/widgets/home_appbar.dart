import 'package:flutter/material.dart';
import 'package:todo_explorer/core/themes/app_textstyles.dart';
import 'package:todo_explorer/modules/home_screen/home_screen_controller.dart';

import '../../../core/utils/exports.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final HomeScreenController controller;

  const HomeAppBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(AppConstants.appName, style: AppTextStyles.headingMedium),
      elevation: 0,
      backgroundColor: AppColors.appBaseColor,
      scrolledUnderElevation: 0,
      actions: [_buildSyncStatus(), _buildSearchSwitch(), _buildSortMenu()],
    );
  }

  // 🌐 Sync Status Icon
  Widget _buildSyncStatus() {
    return Obx(() {
      if (!controller.isOnline.value) {
        return Icon(
          Icons.cloud_off,
          color: AppColors.cloudOffColor,
        ).paddingSymmetric(horizontal: 12);
      }

      if (controller.isSynced.value) {
        return Icon(
          Icons.cloud_done,
          color: AppColors.cloudSyncedColor,
        ).paddingSymmetric(horizontal: 12);
      }

      return Icon(
        Icons.sync,
        color: AppColors.cloudSyncingColor,
      ).paddingSymmetric(horizontal: 12).onTap(controller.syncData);
    });
  }

  // 🔍 Search as Filter Toggle
  Widget _buildSearchSwitch() {
    return Obx(
      () => Switch(
        value: controller.searchAsFilter.value,
        onChanged: (val) => controller.searchAsFilter.value = val,
      ),
    );
  }

  // 📊 Sort Menu
  Widget _buildSortMenu() {
    return PopupMenuButton<SortType>(
      onSelected: (value) => controller.sortType.value = value,
      itemBuilder: (_) => [
        _menuItem(SortType.titleAsc, AppConstants.sortAtoZ),
        _menuItem(SortType.titleDesc, AppConstants.sortZtoA),
        _menuItem(SortType.completedFirst, AppConstants.sortCompleteFirst),
        _menuItem(SortType.incompleteFirst, AppConstants.sortInCompleteFirst),
      ],
    );
  }

  CheckedPopupMenuItem<SortType> _menuItem(SortType type, String title) {
    return CheckedPopupMenuItem(
      value: type,
      checked: controller.sortType.value == type,
      child: Text(title),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
