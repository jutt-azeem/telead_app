import 'course.dart';

class CourseFilter {
  const CourseFilter({
    this.query = '',
    this.category,
    this.minPrice = 0,
    this.maxPrice = 100,
    this.minRating = 0,
    this.level,
  });

  final String query;
  final String? category;
  final double minPrice;
  final double maxPrice;
  final double minRating;
  final String? level;

  CourseFilter copyWith({
    String? query,
    String? category,
    bool clearCategory = false,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    String? level,
    bool clearLevel = false,
  }) {
    return CourseFilter(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      level: clearLevel ? null : (level ?? this.level),
    );
  }

  int get activeCount =>
      (category != null ? 1 : 0) +
          ((minPrice > 0 || maxPrice < 100) ? 1 : 0) +
          (minRating > 0 ? 1 : 0) +
          (level != null ? 1 : 0);

  bool matches(Course c) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final hay = '${c.title} ${c.category} ${c.tags.join(' ')}'.toLowerCase();
      if (!hay.contains(q)) return false;
    }
    if (category != null && c.category != category) return false;
    if (c.price < minPrice) return false;
    if (maxPrice < 100 && c.price > maxPrice) return false;
    if (c.rating < minRating) return false;
    if (level != null && c.level != level) return false;
    return true;
  }
}