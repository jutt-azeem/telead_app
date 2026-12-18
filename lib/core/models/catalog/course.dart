import 'package:cloud_firestore/cloud_firestore.dart';

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.thumbnailUrl,
    required this.mentorId,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.studentCount,
    required this.tags,
  });

  final String id;
  final String title;
  final String category;
  final String level;
  final String thumbnailUrl;
  final String mentorId;
  final double price;
  final double originalPrice;
  final double rating;
  final int studentCount;
  final List<String> tags;

  factory Course.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Course(
      id: doc.id,
      title: d['title'] as String? ?? '',
      category: d['category'] as String? ?? '',
      level: d['level'] as String? ?? '',
      thumbnailUrl: d['thumbnailUrl'] as String? ?? '',
      mentorId: d['mentorId'] as String? ?? '',
      price: (d['price'] as num? ?? 0).toDouble(),
      originalPrice: (d['originalPrice'] as num? ?? 0).toDouble(),
      rating: (d['rating'] as num? ?? 0).toDouble(),
      studentCount: (d['studentCount'] as num? ?? 0).toInt(),
      tags: List<String>.from(d['tags'] as List? ?? const []),
    );
  }
}