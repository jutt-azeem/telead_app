import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';
import '../data/dummy_data.dart';
import '../widgets/app_bottom_nav.dart';
import 'search_screen.dart';

/// Screen 20 - Top Mentors
class TopMentorsScreen extends StatelessWidget {
  const TopMentorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mentors = DummyData.topMentors;
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.navy),
        title: Text('Top Mentors', style: AppTextStyles.heading),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.navy, size: 28),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        itemCount: mentors.length,
        separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE6EEF9)),
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(children: [
            // TODO: replace with mentor photo asset
            const CircleAvatar(radius: 33, backgroundColor: Colors.black),
            const SizedBox(width: 18),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(mentors[i].name, style: AppTextStyles.cardTitle.copyWith(fontSize: 20)),
                const SizedBox(height: 4),
                Text(mentors[i].field, style: AppTextStyles.body),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}