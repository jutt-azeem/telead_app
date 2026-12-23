import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import '../data/providers.dart';
import '../models/catalog/course.dart';
import '../widgets/catalog/app_chip.dart';
import '../widgets/catalog/course_list_card.dart';
import '../widgets/catalog/screen_header.dart';

/// Screen 26 - My Bookmark. Screen 27 (remove sheet) opens from the card's bookmark icon.
class MyBookmarkScreen extends ConsumerWidget {
  const MyBookmarkScreen({super.key, this.onCourseTap});
  final void Function(Course course)? onCourseTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(bookmarkedCoursesProvider);
    final selectedRaw = ref.watch(bookmarkCategoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: 'My Bookmark'),
              Expanded(
                child: saved.when(
                  loading: () =>
                  const Center(child: CircularProgressIndicator()),
                  error: (_, __) =>
                  const Center(child: Text('Something went wrong')),
                  data: (list) {
                    final cats = ['All', ...{...list.map((c) => c.category)}];
                    final selected =
                    cats.contains(selectedRaw) ? selectedRaw : 'All';
                    final shown = selected == 'All'
                        ? list
                        : list.where((c) => c.category == selected).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 44,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: cats.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(width: 12),
                            itemBuilder: (_, i) => AppChip(
                              label: cats[i],
                              selected: cats[i] == selected,
                              selectedColor: AppColors.teal,
                              onTap: () => ref
                                  .read(bookmarkCategoryProvider.notifier)
                                  .state = cats[i],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: shown.isEmpty
                              ? const Center(child: Text('No bookmarks yet'))
                              : ListView.builder(
                            itemCount: shown.length,
                            itemBuilder: (_, i) => CourseListCard(
                              course: shown[i],
                              onTap: () => onCourseTap?.call(shown[i]),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}