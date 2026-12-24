import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../course/certificate_pdf.dart';
import 'enrollment_repository.dart';
import 'ui.dart';

typedef _Certificate = ({
String name,
String date,
DateTime? completedAt,
String id,
String mentor,
});

/// Screen 38
class CertificateScreen extends StatelessWidget {
  final MyCourse course;
  const CertificateScreen({super.key, required this.course});

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  Future<_Certificate> _load() async {
    final db = FirebaseFirestore.instance;
    final uid = EnrollmentRepository().uid;
    final enrollmentId = '${uid}_${course.courseId}';
    final user = (await db.collection('users').doc(uid).get()).data();
    final e = (await db.collection('enrollments').doc(enrollmentId).get()).data();
    final c = (await db.collection('courses').doc(course.courseId).get()).data();
    final mentorId = c?['mentorId'] as String?;
    final mentor = mentorId == null || mentorId.isEmpty
        ? null
        : (await db.collection('mentors').doc(mentorId).get()).data();
    final tx = await db
        .collection('transactions')
        .where('userId', isEqualTo: uid)
        .where('courseId', isEqualTo: course.courseId)
        .get();
    final d = (e?['completedAt'] as Timestamp?)?.toDate();
    return (
    name: (user?['fullName'] ?? 'Student') as String,
    date: d == null ? '-' : '${_months[d.month - 1]} ${d.day}, ${d.year}',
    completedAt: d,
    id: tx.docs.isEmpty ? enrollmentId : tx.docs.first.id,
    mentor: (mentor?['name'] ?? 'Telead Mentor') as String,
    );
  }

  Future<void> _download(BuildContext context, _Certificate c) async {
    final messenger = ScaffoldMessenger.of(context);
    void message(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));

    final completedAt = c.completedAt;
    if (completedAt == null) {
      message('Completion date nahi mili (completedAt)');
      return;
    }
    // Verification record. Fail ho to bhi PDF banegi.
    FirebaseFirestore.instance.collection('certificates').doc(c.id).set({
      'userId': EnrollmentRepository().uid,
      'studentName': c.name,
      'courseTitle': course.title,
      'completedAt': Timestamp.fromDate(completedAt),
    }).catchError((Object e) => message('Verification record save nahi hua'));

    try {
      await shareCertificate(
        studentName: c.name,
        courseTitle: course.title,
        certificateId: c.id,
        completedAt: completedAt,
      );
    } catch (e) {
      message('PDF nahi bani: $e');
    }
  }

  Widget _line(String t, double size, {Color color = navy, bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(t,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: size,
                color: color,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
      );

  Widget _sign(String t, double size) => Text(t,
      textAlign: TextAlign.center,
      style: GoogleFonts.dancingScript(fontSize: size, color: navy));

  @override
  Widget build(BuildContext context) => PhoneFrame(
    child: Scaffold(
      backgroundColor: bg,
      appBar: appBar(course.title),
      body: FutureBuilder<_Certificate>(
        future: _load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Could not load certificate'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final c = snap.data!;
          const grey = Color(0xFF545454);
          return ListView(padding: const EdgeInsets.all(24), children: [
            SearchBox(hint: course.title),
            const SizedBox(height: 20),
            Container(
              decoration: card,
              clipBehavior: Clip.antiAlias,
              child: CustomPaint(
                painter: _Waves(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
                  child: Column(children: [
                    const Icon(Icons.ondemand_video, size: 64, color: blue),
                    const SizedBox(height: 16),
                    _line('Certificate of Completion', 19, bold: true),
                    _line('This Certifies that', 13, color: grey),
                    _line(c.name, 20, color: const Color(0xFF342DA1), bold: true),
                    _line(
                        'Has Successfully Completed the Telead Training Program, Entitled.',
                        12,
                        color: grey),
                    const SizedBox(height: 14),
                    _line('${course.title} Course', 16, bold: true),
                    _line('Issued on ${c.date}', 12, color: grey),
                    _line('ID: ${c.id}', 12),
                    const SizedBox(height: 14),
                    _sign(c.name, 30),
                    const SizedBox(height: 10),
                    _sign(c.mentor, 20),
                    _line(c.mentor, 15, bold: true),
                    _line('Issued on ${c.date}', 12, color: grey),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 28),
            BigButton('Download Certificate', () => _download(context, c)),
          ]);
        },
      ),
    ),
  );
}

/// Purple top-right and orange bottom-left shapes.
class _Waves extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawPath(
        Path()
          ..moveTo(w * .52, 0)
          ..cubicTo(w * .85, h * .05, w * .65, h * .18, w * .83, h * .18)
          ..cubicTo(w * .97, h * .2, w * .72, h * .3, w, h * .4)
          ..lineTo(w, 0)
          ..close(),
        Paint()..color = const Color(0xFF342DA1));
    canvas.drawPath(
        Path()
          ..moveTo(0, h * .7)
          ..cubicTo(w * .25, h * .82, 0, h * .82, w * .1, h * .86)
          ..cubicTo(w * .2, h * .91, w * .06, h * .93, w * .32, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = const Color(0xFFFF9C07));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}