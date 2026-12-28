// lib/core/data/ai_service.dart
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

typedef Course = Map<String, dynamic>;

class AiService {
  // flutter run --dart-define=AI_BASE_URL=https://your-api.onrender.com
  static const baseUrl = String.fromEnvironment('AI_BASE_URL');

  final _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    if (baseUrl.isEmpty) throw Exception('AI_BASE_URL set nahi hai');
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    final res = await http
        .post(Uri.parse('$baseUrl/api/v1/ai/$path'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw Exception('API error ${res.statusCode}');
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  // Firestore se courses, AI ke ranking order mein
  Future<List<Course>> _byIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final snap = await _db
        .collection('courses')
        .where(FieldPath.documentId, whereIn: ids.take(10).toList())
        .get();
    final map = {for (final d in snap.docs) d.id: {...d.data(), 'courseId': d.id}};
    return [for (final id in ids) if (map[id] != null) map[id]!];
  }

  Future<List<Course>> _all() async {
    final snap = await _db.collection('courses').limit(100).get();
    return [for (final d in snap.docs) {...d.data(), 'courseId': d.id}];
  }

  Future<List<Course>> recommendations() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final user = (await _db.collection('users').doc(uid).get()).data();
      final done = await _db
          .collection('enrollments')
          .where('userId', isEqualTo: uid)
          .get();
      final data = await _post('recommend', {
        'user_id': uid,
        'interests': user?['interests'] ?? [],
        'completed_courses': [
          for (final d in done.docs)
            if (d.data()['status'] == 'completed') d.data()['courseId']
        ],
      });
      final list = await _byIds([
        for (final r in data['recommended_courses'] as List) r['course_id'] as String
      ]);
      if (list.isNotEmpty) return list;
    } catch (_) {/* neeche fallback */}
    final all = await _all();
    all.sort((a, b) => ((b['rating'] ?? 0) as num).compareTo((a['rating'] ?? 0) as num));
    return all.take(10).toList();
  }

  Future<List<Course>> search(String query) async {
    try {
      final data = await _post('smart-search', {'query': query, 'filters': {}});
      return await _byIds(List<String>.from(data['matched_courses'] ?? []));
    } catch (_) {
      final q = query.toLowerCase();
      return (await _all())
          .where((c) => '${c['title']} ${c['category']} ${c['tags']}'.toLowerCase().contains(q))
          .toList();
    }
  }

  Future<Map<String, dynamic>> summarize(
      String courseId, String lessonId, String transcript) =>
      _post('summarize-lesson', {
        'course_id': courseId,
        'lesson_id': lessonId,
        'transcript_text': transcript,
      });
}