import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';
import '../data/dummy_data.dart';
import '../widgets/ai_widgets.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_search_field.dart';
import '../widgets/course_card.dart';
import '../widgets/filter_chip_item.dart';
import '../widgets/promo_banner.dart';
import '../widgets/section_header.dart';
import 'category_screen.dart';
import 'search_screen.dart';
import 'courses_list_screen.dart';
import 'notifications_screen.dart';
import 'my_bookmark_screen.dart';

/// Screen 16 - Home
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategoryTab = 0;
  String _selectedFilter = 'All';

  void _go(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final courses = _selectedFilter == 'All'
        ? DummyData.courses
        : DummyData.courses.where((c) => c.category == _selectedFilter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _header(),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AppSearchField(
                readOnly: true,
                trailingIcon: Icons.tune,
                onTap: () => _go(const SearchScreen()),
              ),
            ),
            const SizedBox(height: 24),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 24), child: PromoBanner()),
            const SizedBox(height: 24),
            _categoriesSection(),
            const SizedBox(height: 24),
            _recommendedSection(),
            const SizedBox(height: 24),
            _popularSection(courses),
            const SizedBox(height: 24),
            _mentorsSection(),
            const SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }

  Widget _recommendedSection() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(title: 'Recommended For You', onSeeAll: () => _go(const CoursesListScreen())),
      const SizedBox(height: 14),
      RecommendedCourses(onTap: (_) => _go(const CoursesListScreen())),
    ]),
  );

  Widget _circleIcon(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.teal, width: 2)),
      child: Icon(icon, color: AppColors.teal),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(FirebaseAuth.instance.currentUser?.uid)
                .snapshots(),
            builder: (context, snap) {
              final name = snap.data?.data()?['fullName'] ??
                  FirebaseAuth.instance.currentUser?.displayName ??
                  'Student';
              return Text('Hi, $name',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.heading.copyWith(fontSize: 24));
            },
          ),
          const SizedBox(height: 6),
          Text('What Would you like to learn Today?\nSearch Below.', style: AppTextStyles.body),
        ]),
      ),
      _circleIcon(Icons.bookmark_border, () => _go(const MyBookmarkScreen())),
      const SizedBox(width: 12),
      _circleIcon(Icons.notifications_none, () => _go(const NotificationsScreen())),
    ]),
  );

  Widget _categoriesSection() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SectionHeader(title: 'Categories', onSeeAll: () => _go(const CategoryScreen())),
    ),
    const SizedBox(height: 14),
    SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: DummyData.homeCategoryTabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 26),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => setState(() => _selectedCategoryTab = i),
          child: Text(DummyData.homeCategoryTabs[i],
              style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 19,
                  color: i == _selectedCategoryTab ? AppColors.primaryBlue : AppColors.lightGrey)),
        ),
      ),
    ),
  ]);

  Widget _popularSection(List courses) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SectionHeader(title: 'Popular Courses', onSeeAll: () => _go(const CoursesListScreen())),
    ),
    const SizedBox(height: 14),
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
            selected: label == _selectedFilter,
            onTap: () => setState(() => _selectedFilter = label),
          );
        },
      ),
    ),
    const SizedBox(height: 18),
    SizedBox(
      height: 280,
      child: courses.isEmpty
          ? Center(child: Text('No courses found', style: AppTextStyles.body))
          : ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
        itemCount: courses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (_, i) => CourseCardVertical(
          course: courses[i],
          onBookmark: () => setState(() => courses[i].isBookmarked = !courses[i].isBookmarked),
        ),
      ),
    ),
  ]);

  Widget _mentorsSection() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SectionHeader(
          title: 'Top Mentor',
          onSeeAll: () => _go(const CoursesListScreen(initialTab: SearchTab.mentors))),
    ),
    const SizedBox(height: 16),
    SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: DummyData.homeMentors.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (_, i) => Column(children: [
          // TODO: replace with mentor photo asset
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(22)),
          ),
          const SizedBox(height: 8),
          Text(DummyData.homeMentors[i].name, style: AppTextStyles.small.copyWith(fontSize: 15)),
        ]),
      ),
    ),
  ]);
}