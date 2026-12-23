import 'package:cloud_firestore/cloud_firestore.dart';

/// TEMPORARY: testing data. Run once, then remove the call from main.dart.
Future<void> seedCatalog() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  final courses = <Map<String, dynamic>>[
    {'id': 'c_01', 'title': 'Graphic Design Advanced', 'category': 'Graphic Design', 'level': 'Advanced', 'price': 28, 'originalPrice': 42, 'rating': 4.2, 'studentCount': 7830},
    {'id': 'c_02', 'title': 'Advertisement Design', 'category': 'Graphic Design', 'level': 'Intermediate', 'price': 42, 'originalPrice': 61, 'rating': 3.9, 'studentCount': 12680},
    {'id': 'c_03', 'title': 'Intro to 3D Modeling', 'category': '3D Design', 'level': 'Beginner', 'price': 35, 'originalPrice': 50, 'rating': 4.5, 'studentCount': 5400},
    {'id': 'c_04', 'title': 'Art History Basics', 'category': 'Arts & Humanities', 'level': 'Beginner', 'price': 20, 'originalPrice': 30, 'rating': 4.0, 'studentCount': 2100},
    {'id': 'c_05', 'title': 'Flutter App Development', 'category': 'Programming', 'level': 'Intermediate', 'price': 37, 'originalPrice': 41, 'rating': 4.7, 'studentCount': 990},
    {'id': 'c_06', 'title': 'Web Developer Concepts', 'category': 'Web Development', 'level': 'Intermediate', 'price': 56, 'originalPrice': 71, 'rating': 4.9, 'studentCount': 14580},
    {'id': 'c_07', 'title': 'Digital Marketing Career', 'category': 'SEO & Marketing', 'level': 'Beginner', 'price': 67, 'originalPrice': 84, 'rating': 4.2, 'studentCount': 10252},
    {'id': 'c_08', 'title': 'Advance Diploma in Graphics', 'category': 'Graphic Design', 'level': 'Advanced', 'price': 39, 'originalPrice': 46, 'rating': 4.0, 'studentCount': 12680},
  ];

  for (final c in courses) {
    final id = c['id'] as String;
    batch.set(db.collection('courses').doc(id), {
      'title': c['title'],
      'category': c['category'],
      'level': c['level'],
      'price': c['price'],
      'originalPrice': c['originalPrice'],
      'rating': c['rating'],
      'studentCount': c['studentCount'],
      'thumbnailUrl': '',
      'mentorId': 'm_01',
      'tags': [(c['category'] as String).toLowerCase()],
    });
  }

  final mentors = <List<dynamic>>[
    ['m_01', 'Branden S. Baker', '3D Design', 4.8],
    ['m_02', 'Gregory M. Padgett', '3D Design', 4.6],
    ['m_03', 'Marie F. Munoz', '3D Design', 4.5],
    ['m_04', 'Sandra C. Florence', 'Graphic Design', 4.7],
    ['m_05', 'Justin W. Foxwell', 'Programming', 4.4],
    ['m_06', 'William S. Cunningham', 'Graphic Design', 4.9],
  ];

  for (final m in mentors) {
    batch.set(db.collection('mentors').doc(m[0] as String), {
      'name': m[1],
      'title': m[2],
      'rating': m[3],
      'avatarUrl': '',
    });
  }

  await batch.commit();
}