import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';
import '../models/course.dart';

const _cardShadow = [BoxShadow(color: AppColors.shadow, blurRadius: 14, offset: Offset(0, 4))];

Widget _bookmark(Course c, VoidCallback onTap) => GestureDetector(
  onTap: onTap,
  child: Icon(c.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
      color: AppColors.teal, size: 26),
);

Widget _divider() => Container(
    width: 1.5, height: 16, margin: const EdgeInsets.symmetric(horizontal: 10), color: AppColors.navy);

Widget _ratingRow(Course c) => Row(children: [
  const Icon(Icons.star, color: AppColors.star, size: 18),
  const SizedBox(width: 4),
  Text('${c.rating}', style: AppTextStyles.small),
  _divider(),
  Text('${c.students} Std', style: AppTextStyles.small),
]);

/// Big card used in the Home horizontal list (image on top).
class CourseCardVertical extends StatelessWidget {
  final Course course;
  final VoidCallback onBookmark;

  const CourseCardVertical({super.key, required this.course, required this.onBookmark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: _cardShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // TODO: replace with Image.asset / network image from the UI Kit
        Container(height: 130, width: double.infinity, color: Colors.black),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(course.category, style: AppTextStyles.courseCategory),
              _bookmark(course, onBookmark),
            ]),
            const SizedBox(height: 4),
            Text(course.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.cardTitle),
            const SizedBox(height: 10),
            Row(children: [
              Text('\$${course.price.toStringAsFixed(0)}', style: AppTextStyles.price),
              _divider(),
              const Icon(Icons.star, color: AppColors.star, size: 18),
              const SizedBox(width: 4),
              Text('${course.rating}', style: AppTextStyles.small),
              _divider(),
              Text('${course.students} Std', style: AppTextStyles.small),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// Row card used in the Popular Courses list (image on the left).
class CourseCardHorizontal extends StatelessWidget {
  final Course course;
  final VoidCallback onBookmark;

  const CourseCardHorizontal({super.key, required this.course, required this.onBookmark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: _cardShadow),
      child: Row(children: [
        // TODO: replace with the real course thumbnail
        Container(width: 130, color: Colors.black),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Flexible(child: Text(course.category, overflow: TextOverflow.ellipsis, style: AppTextStyles.courseCategory)),
                _bookmark(course, onBookmark),
              ]),
              Text(course.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.cardTitle),
              Row(children: [
                Text('\$${course.price.toStringAsFixed(0)}', style: AppTextStyles.price),
                const SizedBox(width: 8),
                Text('\$${course.oldPrice.toStringAsFixed(0)}', style: AppTextStyles.oldPrice),
              ]),
              _ratingRow(course),
            ]),
          ),
        ),
      ]),
    );
  }
}