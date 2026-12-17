import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';

/// Pill-shaped filter chip (teal when selected).
class FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const FilterChipItem({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: selected ? AppColors.teal : AppColors.chipBg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(label,
            style: AppTextStyles.small.copyWith(
                fontSize: 15, color: selected ? Colors.white : AppColors.navy)),
      ),
    );
  }
}