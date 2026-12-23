import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'course_widgets.dart';
import 'course_details_screen.dart';

/// Screens 29 & 30
class MentorDetailsScreen extends StatefulWidget {
  const MentorDetailsScreen(this.mentorId, {super.key});
  final String mentorId;
  @override
  State<MentorDetailsScreen> createState() => _MentorState();
}

class _MentorState extends State<MentorDetailsScreen> {
  int tab = 0;

  Widget stat(Object? v, String label) =>
      Column(children: [Text('${v ?? 0}', style: ts(18)), Text(label)]);

  Widget courseRow(Json c) => Row(children: [
    ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(c['thumbnailUrl'] ?? '',
            width: 110,
            height: 110,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(width: 110, height: 110, color: Colors.black))),
    const SizedBox(width: 12),
    Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c['category'] ?? '', style: ts(12, kOrange)),
          Text(c['title'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15)),
          Text('\$${c['price'] ?? 0}', style: ts(17, kBlue)),
          Text('★ ${c['rating'] ?? 0}  |  ${c['studentCount'] ?? 0} Std', style: ts(12)),
        ])),
  ]);

  @override
  Widget build(BuildContext context) {
    final ref = db.doc('mentors/${widget.mentorId}');
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Phone(Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(backgroundColor: Colors.white),
        body: Live<Json>(ref.snapshots().map((d) => d.data() ?? {}), (m) {
          final following = (m['followers'] as List? ?? []).contains(uid);
          return ListView(padding: const EdgeInsets.all(20), children: [
            Center(child: avatar(m['avatarUrl'], 56)),
            Center(child: Text(m['name'] ?? '', style: ts(21))),
            Center(child: Text(m['title'] ?? '')),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              stat(m['totalCourses'], 'Courses'),
              stat(m['totalStudents'], 'Students'),
              stat(m['ratingCount'], 'Ratings'),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          backgroundColor: kTint,
                          foregroundColor: kDark,
                          minimumSize: const Size.fromHeight(52)),
                      onPressed: () => ref.update({
                        'followers': following
                            ? FieldValue.arrayRemove([uid])
                            : FieldValue.arrayUnion([uid])
                      }),
                      child: Text(following ? 'Following' : 'Follow'))),
              const SizedBox(width: 16),
              Expanded(
                  child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: kBlue,
                          minimumSize: const Size.fromHeight(52)),
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Chat coming on Day 10'))),
                      child: const Text('Message'))),
            ]),
            const SizedBox(height: 16),
            Text(m['bio'] ?? '', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Tabs(const ['Courses', 'Ratings'], tab, (i) => setState(() => tab = i)),
            Live<QuerySnapshot<Json>>(
                db.collection('courses').where('mentorId', isEqualTo: widget.mentorId).snapshots(),
                    (q) {
                  if (q.docs.isEmpty) return const Center(child: Text('No courses yet'));
                  if (tab == 0) {
                    return Column(children: [
                      for (final d in q.docs)
                        InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => CourseDetailsScreen(courseId: d.id))),
                            child: Box(pad: 12, child: courseRow(d.data()))),
                    ]);
                  }
                  return Live<List<Json>>(
                      db.collection('reviews')
                          .where('courseId', whereIn: q.docs.take(30).map((d) => d.id).toList())
                          .snapshots()
                          .map(docs),
                          (r) => r.isEmpty
                          ? const Center(child: Text('No ratings yet'))
                          : Column(children: [for (final x in r) ReviewTile(x)]));
                }),
          ]);
        })));
  }
}