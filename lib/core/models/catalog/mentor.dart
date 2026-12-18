import 'package:cloud_firestore/cloud_firestore.dart';

class Mentor {
  const Mentor({
    required this.id,
    required this.name,
    required this.title,
    required this.avatarUrl,
    required this.rating,
  });

  final String id;
  final String name;
  final String title;
  final String avatarUrl;
  final double rating;

  factory Mentor.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Mentor(
      id: doc.id,
      name: d['name'] as String? ?? '',
      title: d['title'] as String? ?? '',
      avatarUrl: d['avatarUrl'] as String? ?? '',
      rating: (d['rating'] as num? ?? 0).toDouble(),
    );
  }
}