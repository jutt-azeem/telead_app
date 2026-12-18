import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text.dart';
import '../../models/catalog/course.dart';
import 'course_list_card.dart';

/// Screen 27 - "Remove From Bookmark?" bottom sheet. Returns true if confirmed.
Future<bool?> showRemoveBookmarkSheet(BuildContext context, Course course) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.background,
    barrierColor: const Color(0xF53E3F5E),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Remove From Bookmark?',
                style: AppText.heading.copyWith(fontSize: 22)),
            const SizedBox(height: 24),
            CourseListCard(course: course, interactive: false),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _SheetButton(
                    label: 'Cancel',
                    filled: false,
                    onTap: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: _SheetButton(
                    label: 'Yes, Remove',
                    filled: true,
                    onTap: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _SheetButton extends StatelessWidget {
  const _SheetButton(
      {required this.label, required this.filled, required this.onTap});
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.softBlue,
          borderRadius: BorderRadius.circular(30),
          border: filled ? null : Border.all(color: AppColors.softBlueBorder),
          boxShadow: filled
              ? [
            BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 14,
                offset: const Offset(0, 6))
          ]
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: AppText.heading.copyWith(
                      fontSize: 17,
                      color: filled ? Colors.white : AppColors.dark)),
            ),
            if (filled)
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward,
                    color: AppColors.primary),
              ),
          ],
        ),
      ),
    );
  }
}