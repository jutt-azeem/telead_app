import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentService {
  final _db = FirebaseFirestore.instance;

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Pehle login karein');
    return user.uid;
  }

  // Simulated payment: transaction aur enrollment aik saath bante hain
  Future<String> enroll({
    required String courseId,
    required String courseTitle,
    required String category,
    required num amount,
    required String paymentMethod,
  }) async {
    final uid = _uid;
    final now = DateTime.now().millisecondsSinceEpoch;
    final txId = 'SK$now';
    final barcodeId = '$now${100 + Random().nextInt(900)}';

    final enrollmentId = '${uid}_$courseId';
    final enrollmentRef = _db.collection('enrollments').doc(enrollmentId);
    final txRef = _db.collection('transactions').doc(txId);

    await _db.runTransaction((t) async {
      final existing = await t.get(enrollmentRef);
      if (existing.exists) {
        throw Exception('Aap is course mein pehle se enrolled hain');
      }

      t.set(txRef, {
        'txId': txId,
        'barcodeId': barcodeId,
        'userId': uid,
        'courseId': courseId,
        'courseTitle': courseTitle,
        'category': category,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'status': 'paid',
        'createdAt': FieldValue.serverTimestamp(),
      });

      t.set(enrollmentRef, {
        'enrollmentId': enrollmentId,
        'userId': uid,
        'courseId': courseId,
        'status': 'ongoing',
        'progressPercent': 0,
        'completedLessonIds': <String>[],
        'lastWatchedLessonId': '',
        'certificateUrl': '',
        'enrolledAt': FieldValue.serverTimestamp(),
        'completedAt': null,
      });
    });

    return txId;
  }

  // Current user ki transactions (Transactions screen ke liye)
  Stream<QuerySnapshot<Map<String, dynamic>>> myTransactions() {
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: _uid)
        .snapshots();
  }
}