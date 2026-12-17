/// A single course shown on Home and Popular Courses screens.
class Course {
  final String category;
  final String title;
  final double price;
  final double oldPrice;
  final double rating;
  final int students;
  bool isBookmarked;

  Course({
    required this.category,
    required this.title,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.students,
    this.isBookmarked = false,
  });
}