import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../constants/app_text_styles.dart';
import '../data/dummy_data.dart';
import '../widgets/app_search_field.dart';
import '../widgets/section_header.dart';
import 'popular_courses_screen.dart';

/// Screen 18 - Search (with recent searches)
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  late final List<String> _recents = List.of(DummyData.recentSearches);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Opens the results list for the given query and remembers it in recents.
  void _search(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    setState(() {
      _recents.remove(q);
      _recents.insert(0, q);
    });
    Navigator.push(context, MaterialPageRoute(builder: (_) => PopularCoursesScreen(searchQuery: q)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.navy),
        title: Text('Search', style: AppTextStyles.heading),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 8),
          AppSearchField(
            controller: _controller,
            autofocus: true,
            onSubmitted: _search,
            onTrailingTap: () => _search(_controller.text),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'Recents Search', onSeeAll: () {}),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: _recents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (_, i) => InkWell(
                onTap: () {
                  _controller.text = _recents[i];
                  _search(_recents[i]);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(_recents[i], style: AppTextStyles.body.copyWith(color: AppColors.grey.withAlpha(180), fontSize: 17)),
                    GestureDetector(
                      onTap: () => setState(() => _recents.removeAt(i)),
                      child: const Icon(Icons.close, size: 20, color: AppColors.navy),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}