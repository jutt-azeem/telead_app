import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text.dart';
import '../../models/catalog/course_filter.dart';
import '../../data/providers.dart';
import 'app_chip.dart';

/// Screen 22 - Courses List Filter (Category, Price, Rating, Level per SRS Module 3).
Future<void> showCourseFilterSheet(BuildContext context,
    {required List<String> categories}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
    builder: (_) => FilterSheet(categories: categories),
  );
}

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key, required this.categories});
  final List<String> categories;

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late CourseFilter _draft;
  static const _ratings = <double>[0, 3.5, 4.0, 4.5];
  static const _levels = ['Beginner', 'Intermediate', 'Advanced'];

  @override
  void initState() {
    super.initState();
    _draft = ref.read(courseFilterProvider);
  }

  Widget _section(String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.heading.copyWith(fontSize: 19)),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                    color: AppColors.grey,
                    borderRadius: BorderRadius.circular(3))),
            const SizedBox(height: 20),
            Text('Filter', style: AppText.heading.copyWith(fontSize: 22)),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section(
                      'Category',
                      Wrap(spacing: 10, runSpacing: 10, children: [
                        AppChip(
                          label: 'All',
                          selected: _draft.category == null,
                          onTap: () => setState(
                                  () => _draft = _draft.copyWith(clearCategory: true)),
                        ),
                        for (final c in widget.categories)
                          AppChip(
                            label: c,
                            selected: _draft.category == c,
                            onTap: () => setState(
                                    () => _draft = _draft.copyWith(category: c)),
                          ),
                      ]),
                    ),
                    _section(
                      'Price',
                      RangeSlider(
                        values: RangeValues(_draft.minPrice, _draft.maxPrice),
                        min: 0,
                        max: 100,
                        divisions: 20,
                        activeColor: AppColors.primary,
                        inactiveColor: AppColors.softBlue,
                        labels: RangeLabels(
                          '\$${_draft.minPrice.round()}',
                          _draft.maxPrice >= 100
                              ? '\$100+'
                              : '\$${_draft.maxPrice.round()}',
                        ),
                        onChanged: (v) => setState(() => _draft =
                            _draft.copyWith(minPrice: v.start, maxPrice: v.end)),
                      ),
                    ),
                    _section(
                      'Rating',
                      Wrap(spacing: 10, runSpacing: 10, children: [
                        for (final r in _ratings)
                          AppChip(
                            label: r == 0 ? 'All' : '${r.toStringAsFixed(1)}+',
                            selected: _draft.minRating == r,
                            onTap: () => setState(
                                    () => _draft = _draft.copyWith(minRating: r)),
                          ),
                      ]),
                    ),
                    _section(
                      'Level',
                      Wrap(spacing: 10, runSpacing: 10, children: [
                        for (final l in _levels)
                          AppChip(
                            label: l,
                            selected: _draft.level == l,
                            onTap: () => setState(() => _draft =
                            _draft.level == l
                                ? _draft.copyWith(clearLevel: true)
                                : _draft.copyWith(level: l)),
                          ),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _Btn(
                    label: 'Reset',
                    filled: false,
                    onTap: () => setState(() =>
                    _draft = const CourseFilter().copyWith(query: _draft.query)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _Btn(
                    label: 'Apply',
                    filled: true,
                    onTap: () {
                      ref.read(courseFilterProvider.notifier).state = _draft;
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({required this.label, required this.filled, required this.onTap});
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.softBlue,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(label,
          style: AppText.heading.copyWith(
              fontSize: 17, color: filled ? Colors.white : AppColors.dark)),
    ),
  );
}