import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/course/course_details_screen.dart';
import '../../features/course/mentor_details_screen.dart';
import '../constants/app_colors.dart';
import '../constants/app_text.dart';
import '../data/providers.dart';
import '../models/catalog/course.dart';
import '../models/catalog/course_filter.dart';
import '../models/catalog/mentor.dart';
import '../widgets/catalog/course_list_card.dart';
import '../widgets/catalog/filter_sheet.dart';
import '../widgets/catalog/mentor_tile.dart';
import '../widgets/catalog/screen_header.dart';
import '../widgets/catalog/search_filter_bar.dart';
import '../widgets/catalog/tab_pills.dart';

enum SearchTab { courses, mentors }

/// Screens 21 (Courses List), 22 (Filter sheet) and 23 (Mentors List).
class CoursesListScreen extends ConsumerStatefulWidget {
  const CoursesListScreen({
    super.key,
    this.initialQuery = '',
    this.initialTab = SearchTab.courses,
    this.initialCategory,
    this.onCourseTap,
    this.onMentorTap,
    this.bottomNavigationBar,
  });

  final String initialQuery;
  final SearchTab initialTab;
  final String? initialCategory;
  final void Function(Course course)? onCourseTap;
  final void Function(Mentor mentor)? onMentorTap;
  final Widget? bottomNavigationBar;

  @override
  ConsumerState<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends ConsumerState<CoursesListScreen> {
  late final TextEditingController _controller;
  late SearchTab _tab;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    _tab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(courseFilterProvider.notifier).state = CourseFilter(
          query: widget.initialQuery, category: widget.initialCategory);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref
          .read(courseFilterProvider.notifier)
          .update((f) => f.copyWith(query: value));
    });
  }

  void _openFilter() {
    final cats = <String>{
      ...(ref.read(coursesProvider).value ?? const <Course>[])
          .map((c) => c.category)
    }.toList()
      ..sort();
    showCourseFilterSheet(context, categories: cats);
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(courseFilterProvider);
    final courses = ref.watch(filteredCoursesProvider);
    final mentors = ref.watch(filteredMentorsProvider);
    final isCourses = _tab == SearchTab.courses;
    final found = isCourses ? courses.value?.length : mentors.value?.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeader(title: isCourses ? 'Online Courses' : 'Mentors'),
              SearchFilterBar(
                controller: _controller,
                onChanged: _onSearchChanged,
                onFilterTap: _openFilter,
                activeFilters: filter.activeCount,
              ),
              const SizedBox(height: 24),
              TabPills(
                labels: const ['Courses', 'Mentors'],
                selectedIndex: _tab.index,
                onChanged: (i) => setState(() => _tab = SearchTab.values[i]),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: AppText.heading.copyWith(fontSize: 17),
                        children: [
                          const TextSpan(text: 'Result for '),
                          TextSpan(
                              text:
                              '\u201C${filter.query.isEmpty ? 'All' : filter.query}\u201D',
                              style:
                              const TextStyle(color: AppColors.primary)),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text('${found ?? 0} FOUNDS',
                      style: AppText.heading
                          .copyWith(fontSize: 15, color: AppColors.primary)),
                  const Icon(Icons.chevron_right, color: AppColors.primary),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                  child:
                  isCourses ? _courseList(courses) : _mentorList(mentors)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _courseList(AsyncValue<List<Course>> async) => async.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (_, __) => const Center(child: Text('Something went wrong')),
    data: (list) => list.isEmpty
        ? const Center(child: Text('No courses found'))
        : ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) => CourseListCard(
        course: list[i],
        onTap: () =>
            _open(CourseDetailsScreen(courseId: list[i].id)),
      ),
    ),
  );

  Widget _mentorList(AsyncValue<List<Mentor>> async) => async.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (_, __) => const Center(child: Text('Something went wrong')),
    data: (list) => list.isEmpty
        ? const Center(child: Text('No mentors found'))
        : ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) => MentorTile(
        mentor: list[i],
        onTap: () => _open(MentorDetailsScreen(list[i].id)),
      ),
    ),
  );
}