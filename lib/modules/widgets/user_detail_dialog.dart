import 'package:flutter/material.dart';
import 'package:todo_explorer/core/themes/app_textstyles.dart';
import 'package:todo_explorer/core/utils/exports.dart';
import 'package:todo_explorer/data/models/user_model.dart';

class UserDetailsDialog extends StatelessWidget {
  final UserModel user;

  const UserDetailsDialog({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),

      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              user.name ?? AppConstants.userDetails,
              style: AppTextStyles.headingLarge,
            ),
            12.heightBox,
            _row(AppConstants.username, user.username),
            _row(AppConstants.email, user.email),
            _row(AppConstants.phone, user.phone),
            _row(AppConstants.website, user.website),
            12.heightBox,
            _sectionTitle(AppConstants.address),
            Text(
              "${user.address?.street ?? ''}, ${user.address?.city ?? ''}",
              style: AppTextStyles.bodyMedium,
            ),
            12.heightBox,
            _sectionTitle(AppConstants.company),
            Text(user.company?.name ?? "-", style: AppTextStyles.bodyMedium),
            20.heightBox,
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.closeButtonColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppConstants.close,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ).onTap(Get.back),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, String? value) {
    return RichText(
      text: TextSpan(
        text: "$title: ",
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w400),
        children: [
          TextSpan(
            text: value ?? "-",
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ).paddingOnly(bottom: 5);
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
    ).paddingOnly(bottom: 4);
  }
}
