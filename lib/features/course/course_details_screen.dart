import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'course_widgets.dart';
import 'mentor_details_screen.dart';
import 'reviews_screens.dart';

Stream<List<Json>> lessonsOf(String id) => db
    .collection('courses/$id/lessons')
    .orderBy('orderIndex')
    .snapshots()
    .map(docs);

Stream<bool> enrolledIn(String id) => db
    .doc('enrollments/${FirebaseAuth.instance.currentUser!.uid}_$id')
    .snapshots()
    .map((d) => d.exists);

/// Screens 25 & 31
class Curriculum extends StatelessWidget {
  const Curriculum(this.courseId, {super.key});
  final String courseId;
  @override
  Widget build(BuildContext context) => Live<bool>(
      enrolledIn(courseId),
          (enrolled) => Live<List<Json>>(lessonsOf(courseId), (list) {
        if (list.isEmpty) return const Text('No lessons yet');
        String? section;
        final rows = <Widget>[];
        int mins(Json l) =>
            int.tryParse('${l['duration']}'.split(' ').first) ?? 0;
        var number = 0;
        for (var i = 0; i < list.length; i++) {
          final l = list[i];
          if (l['sectionTitle'] != section) {
            section = l['sectionTitle'];
            rows.add(Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(children: [
                  Expanded(
                      child: Text.rich(TextSpan(
                          text: 'Section ${'${++number}'.padLeft(2, '0')} - ',
                          style: ts(15),
                          children: [TextSpan(text: section ?? '', style: ts(15, kBlue))]))),
                  Text(
                      '${list.where((x) => x['sectionTitle'] == section).fold<int>(0, (t, x) => t + mins(x))} Mins',
                      style: ts(12, kBlue)),
                ])));
          }
          final open = enrolled || l['isFreePreview'] == true;
          rows.add(ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                  backgroundColor: kBg,
                  child: Text('${i + 1}'.padLeft(2, '0'), style: ts(13))),
              title: Text(l['title'] ?? '',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15)),
              subtitle: Text(l['duration'] ?? ''),
              trailing: Icon(open ? Icons.play_circle : Icons.lock_outline,
                  color: open ? kBlue : kDark)));
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: rows);
      }));
}

class CurriculumScreen extends StatelessWidget {
  const CurriculumScreen(this.courseId, {super.key});
  final String courseId;
  @override
  Widget build(BuildContext context) => Phone(Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('Curriculum'), backgroundColor: kBg),
      body: ListView(
          padding: const EdgeInsets.all(20),
          children: [Box(child: Curriculum(courseId))]),
      bottomNavigationBar: BigButton(
          'Enroll Course',
              () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Payment coming on Day 7'))))));
}

/// Screen 24
class CourseDetailsScreen extends StatefulWidget {
  const CourseDetailsScreen({super.key, required this.courseId, this.onEnroll});
  final String courseId;
  final void Function(Json course)? onEnroll; // Day 7: payment screen
  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsState();
}

class _CourseDetailsState extends State<CourseDetailsScreen> {
  int tab = 0;
  void open(Widget w) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final id = widget.courseId;
    return Phone(Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(backgroundColor: kBg),
        body: Live<Json>(
            db.doc('courses/$id').snapshots().map((d) => d.data() ?? {}), (c) {
          if (c.isEmpty) return const Center(child: Text('Course not found'));
          return ListView(padding: const EdgeInsets.all(20), children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(c['thumbnailUrl'] ?? '',
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(height: 200, color: Colors.black))),
            const SizedBox(height: 16),
            Box(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${c['category'] ?? ''}   ★ ${c['rating'] ?? 0}', style: ts(13, kOrange)),
                  Text(c['title'] ?? '', style: ts(21)),
                  Text('${c['durationHours'] ?? 0} Hours   \$${c['price'] ?? 0}', style: ts(16, kBlue)),
                  const SizedBox(height: 12),
                  Tabs(const ['About', 'Curriculum'], tab, (i) => setState(() => tab = i)),
                  const SizedBox(height: 12),
                  tab == 0 ? Text(c['subtitle'] ?? '') : Curriculum(id),
                  if (tab == 1)
                    TextButton(
                        onPressed: () => open(CurriculumScreen(id)),
                        child: const Text('View full curriculum')),
                ])),
            Text('Instructor', style: ts(18)),
            if ((c['mentorId'] ?? '') != '')
              Live<Json>(
                  db.doc('mentors/${c['mentorId']}').snapshots().map((d) => d.data() ?? {}),
                      (m) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: avatar(m['avatarUrl'], 28),
                      title: Text(m['name'] ?? '', style: ts(16)),
                      subtitle: Text(m['title'] ?? ''),
                      onTap: () => open(MentorDetailsScreen(c['mentorId'])))),
            Text('What You’ll Get', style: ts(18)),
            for (final item in [
              '${c['level'] ?? 'Beginner'} Level',
              'Access on Mobile',
              'Lifetime Access',
              if (c['hasCertificate'] == true) 'Certificate of Completion',
            ])
              ListTile(dense: true, leading: const Icon(Icons.check_circle_outline), title: Text(item)),
            Row(children: [
              Expanded(child: Text('Reviews', style: ts(18))),
              TextButton(onPressed: () => open(ReviewsScreen(id)), child: const Text('SEE ALL')),
            ]),
            Live<List<Json>>(reviewsOf(id),
                    (r) => Column(children: [for (final x in r.take(2)) ReviewTile(x)])),
          ]);
        }),
        bottomNavigationBar: Live<bool>(enrolledIn(id), (enrolled) {
          return BigButton(enrolled ? 'Already Enrolled' : 'Enroll Course',
                  () async {
                if (enrolled || widget.onEnroll == null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(enrolled ? 'You are enrolled' : 'Payment coming on Day 7')));
                  return;
                }
                final c = await db.doc('courses/$id').get();
                widget.onEnroll!({...?c.data(), 'courseId': id});
              });
        })));
  }
}