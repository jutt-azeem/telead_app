import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';

/// Section title with a "SEE ALL >" action on the right.
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        GestureDetector(
          onTap: onSeeAll,
          child: Row(children: [
            Text('SEE ALL', style: AppTextStyles.seeAll),
            const Icon(Icons.chevron_right, color: AppColors.primaryBlue, size: 22),
          ]),
        ),
      ],
    );
  }
}