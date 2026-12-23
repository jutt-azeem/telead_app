import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text.dart';
import '../../models/catalog/course.dart';
import '../../data/providers.dart';
import 'bookmark_actions.dart';

class CourseListCard extends ConsumerWidget {
  const CourseListCard({
    super.key,
    required this.course,
    this.onTap,
    this.interactive = true,
  });

  final Course course;
  final VoidCallback? onTap;

  /// false inside the "Remove From Bookmark?" sheet (always shows filled bookmark, no taps).
  final bool interactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = !interactive ||
        (ref.watch(bookmarkIdsProvider).value?.contains(course.id) ??
            false);

    return GestureDetector(
      onTap: interactive ? onTap : null,
      child: Container(
        height: 130,
        margin: const EdgeInsets.only(bottom: 16),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: AppColors.dark.withOpacity(0.07),
                blurRadius: 16,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 130,
              height: double.infinity,
              child: course.thumbnailUrl.isEmpty
                  ? const ColoredBox(color: Colors.black)
                  : CachedNetworkImage(
                imageUrl: course.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                const ColoredBox(color: Colors.black12),
                errorWidget: (_, __, ___) =>
                const ColoredBox(color: Colors.black),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(course.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.heading.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.orange)),
                        ),
                        GestureDetector(
                          onTap: interactive
                              ? () => onBookmarkTap(context, ref, course)
                              : null,
                          child: Icon(
                            saved ? Icons.bookmark : Icons.bookmark_border,
                            size: 26,
                            color: saved ? AppColors.teal : AppColors.dark,
                          ),
                        ),
                      ],
                    ),
                    Text(course.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.heading.copyWith(fontSize: 17)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${course.price.toStringAsFixed(0)}',
                            style: AppText.heading.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                        const SizedBox(width: 8),
                        if (course.originalPrice > 0)
                          Text('\$${course.originalPrice.toStringAsFixed(0)}',
                              style: AppText.body.copyWith(
                                  fontSize: 13,
                                  color: AppColors.grey,
                                  decoration: TextDecoration.lineThrough)),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 18, color: AppColors.star),
                        const SizedBox(width: 4),
                        Text(course.rating.toStringAsFixed(1),
                            style: AppText.body.copyWith(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        Container(
                            width: 1.5,
                            height: 14,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            color: AppColors.dark),
                        Text('${course.studentCount} Std',
                            style: AppText.body.copyWith(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}