import 'package:flutter/material.dart';
import 'package:todo_explorer/core/utils/exports.dart';

class FilterChipWidget extends StatelessWidget {
  final String label;
  final TodoFilter type;
  final TodoFilter selectedType;
  final Function(TodoFilter) onSelected;

  const FilterChipWidget({
    super.key,
    required this.label,
    required this.type,
    required this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = selectedType == type;

    return ChoiceChip(
      label: Text(
        label,
        style: context.textTheme.bodyMedium?.copyWith(
          color: AppColors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(type),
      backgroundColor: AppColors.chipBackground,
      selectedColor: AppColors.appSecondaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(
        color: isSelected
            ? AppColors.black
            : AppColors.grey.withValues(alpha: 0.3),
      ),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ).paddingOnly(right: 8);
  }
}
