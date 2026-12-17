import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';
import '../data/dummy_data.dart';
import '../widgets/app_search_field.dart';
import 'popular_courses_screen.dart';

/// Screen 17 - All Category
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final list = DummyData.categories
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.navy),
        title: Text('All Category', style: AppTextStyles.heading),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          const SizedBox(height: 8),
          AppSearchField(showLeadingIcon: false, onChanged: (v) => setState(() => _query = v)),
          const SizedBox(height: 16),
          Expanded(
            child: list.isEmpty
                ? Center(child: Text('No category found', style: AppTextStyles.body))
                : GridView.builder(
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 16, childAspectRatio: 1.15),
              itemBuilder: (_, i) {
                final c = list[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => PopularCoursesScreen(initialFilter: c.name))),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    // Icon is a placeholder for the UI Kit illustration
                    Icon(c.icon, size: 64, color: c.color),
                    const SizedBox(height: 14),
                    Text(c.name,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}