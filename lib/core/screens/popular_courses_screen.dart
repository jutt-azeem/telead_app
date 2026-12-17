import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';
import '../data/dummy_data.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/course_card.dart';
import '../widgets/filter_chip_item.dart';
import 'search_screen.dart';

/// Screen 19 - Popular Courses (filter chips + course list)
class PopularCoursesScreen extends StatefulWidget {
  final String initialFilter;
  final String searchQuery;

  const PopularCoursesScreen({super.key, this.initialFilter = 'All', this.searchQuery = ''});

  @override
  State<PopularCoursesScreen> createState() => _PopularCoursesScreenState();
}

class _PopularCoursesScreenState extends State<PopularCoursesScreen> {
  late String _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    final q = widget.searchQuery.toLowerCase();
    final courses = DummyData.courses.where((c) {
      final matchesChip = _filter == 'All' || c.category == _filter;
      final matchesQuery = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q);
      return matchesChip && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.navy),
        title: Text('Popular Courses', style: AppTextStyles.heading),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.navy, size: 28),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: DummyData.courseFilters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final label = DummyData.courseFilters[i];
              return FilterChipItem(
                label: label,
                selected: label == _filter,
                onTap: () => setState(() => _filter = label),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: courses.isEmpty
              ? Center(child: Text('No courses found', style: AppTextStyles.body))
              : ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
            itemCount: courses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (_, i) => CourseCardHorizontal(
              course: courses[i],
              onBookmark: () => setState(() => courses[i].isBookmarked = !courses[i].isBookmarked),
            ),
          ),
        ),
      ]),
    );
  }
}
