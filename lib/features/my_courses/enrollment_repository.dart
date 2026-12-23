import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Lesson {
  final String id, section, title, duration;
  final int order;
  Lesson(this.id, Map<String, dynamic> d)
      : section = d['sectionTitle'] ?? '',
        title = d['title'] ?? '',
        duration = '${d['duration'] ?? ''}',
        order = (d['orderIndex'] ?? 0).toInt();
}

class MyCourse {
  final String courseId, title, category, thumbnail;
  final double rating, hours;
  final bool completed;
  final int done, total;
  MyCourse(this.courseId, Map<String, dynamic> c,
      {required this.completed, required this.done, required this.total})
      : title = c['title'] ?? 'Untitled course',
        category = c['category'] ?? '',
        thumbnail = c['thumbnailUrl'] ?? '',
        rating = (c['rating'] ?? 0).toDouble(),
        hours = (c['durationHours'] ?? 0).toDouble();

  double get progress => total == 0 ? 0 : done / total;
  String get durationText {
    final m = (hours * 60).round();
    return '${m ~/ 60} Hrs ${(m % 60).toString().padLeft(2, '0')} Mins';
  }
}

class EnrollmentRepository {
  final _db = FirebaseFirestore.instance;
  String get uid => FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> _enrollment(String courseId) =>
      _db.collection('enrollments').doc('${uid}_$courseId');

  Stream<List<MyCourse>> myCourses() => _db
      .collection('enrollments')
      .where('userId', isEqualTo: uid)
      .snapshots()
      .asyncMap((snap) async {
    final list = await Future.wait(snap.docs.map((e) async {
      final id = e.data()['courseId'] as String;
      final ref = _db.collection('courses').doc(id);
      final course = await ref.get();
      if (!course.exists) return null;
      final lessonIds =
      (await ref.collection('lessons').get()).docs.map((d) => d.id).toSet();
      final done = List<String>.from(e.data()['completedLessonIds'] ?? [])
          .where(lessonIds.contains)
          .length;
      return MyCourse(id, course.data()!,
          completed: e.data()['status'] == 'completed',
          done: done,
          total: lessonIds.length);
    }));
    return list.whereType<MyCourse>().toList();
  });

  Stream<List<Lesson>> lessons(String courseId) => _db
      .collection('courses/$courseId/lessons')
      .orderBy('orderIndex')
      .snapshots()
      .map((s) => s.docs.map((d) => Lesson(d.id, d.data())).toList());

  Stream<Set<String>> completedIds(String courseId) => _enrollment(courseId)
      .snapshots()
      .map((d) => Set<String>.from(d.data()?['completedLessonIds'] ?? []));

  Future<void> completeLesson(
      String courseId, String lessonId, List<Lesson> all) async {
    final ref = _enrollment(courseId);
    await _db.runTransaction((tx) async {
      final data = (await tx.get(ref)).data() ?? {};
      final done = Set<String>.from(data['completedLessonIds'] ?? [])
        ..add(lessonId);
      final count = all.where((l) => done.contains(l.id)).length;
      final finished = count == all.length;
      tx.update(ref, {
        'completedLessonIds': done.toList(),
        'lastWatchedLessonId': lessonId,
        'progressPercent': (count * 100 / all.length).round(),
        'status': finished ? 'completed' : 'ongoing',
        if (finished && data['completedAt'] == null)
          'completedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}