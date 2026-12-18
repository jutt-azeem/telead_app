import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/catalog/app_notification.dart';
import '../models/catalog/course.dart';
import '../models/catalog/mentor.dart';

class CatalogRepository {
  CatalogRepository(this._db);
  final FirebaseFirestore _db;

  Stream<List<Course>> watchCourses() => _db
      .collection('courses')
      .orderBy('rating', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(Course.fromDoc).toList());

  Stream<List<Mentor>> watchMentors() => _db
      .collection('mentors')
      .orderBy('rating', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Mentor.fromDoc).toList());

  Stream<Set<String>> watchBookmarkIds(String uid) =>
      _db.collection('bookmarks').doc(uid).snapshots().map((s) =>
      Set<String>.from(s.data()?['savedCourseIds'] as List? ?? const []));

  Future<void> addBookmark(String uid, String courseId) =>
      _db.collection('bookmarks').doc(uid).set({
        'userId': uid,
        'savedCourseIds': FieldValue.arrayUnion([courseId]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> removeBookmark(String uid, String courseId) =>
      _db.collection('bookmarks').doc(uid).set({
        'userId': uid,
        'savedCourseIds': FieldValue.arrayRemove([courseId]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Stream<List<AppNotification>> watchNotifications(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('notifications')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.map(AppNotification.fromDoc).toList());

  Future<void> markNotificationRead(String uid, String id) => _db
      .collection('users')
      .doc(uid)
      .collection('notifications')
      .doc(id)
      .update({'isRead': true});
}