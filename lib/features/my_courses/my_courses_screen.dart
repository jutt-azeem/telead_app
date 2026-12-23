import 'package:flutter/material.dart';
import 'enrollment_repository.dart';
import 'lessons_screen.dart';
import 'certificate_screen.dart';
import 'ui.dart';
import '../../core/widgets/app_bottom_nav.dart';

/// Screens 36 (Completed) and 39 (Ongoing)
class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({super.key});
  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  late final _stream = EnrollmentRepository().myCourses();
  bool _completed = true;
  String _query = '';

  Widget _tab(String label, bool value) => Expanded(
    child: FilledButton(
      onPressed: () => setState(() => _completed = value),
      style: FilledButton.styleFrom(
          backgroundColor: _completed == value ? teal : soft,
          foregroundColor: _completed == value ? Colors.white : navy,
          minimumSize: const Size.fromHeight(48)),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    ),
  );

  @override
  Widget build(BuildContext context) => PhoneFrame(
    child: Scaffold(
      backgroundColor: bg,
      appBar: appBar('My Courses'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          SearchBox(onChanged: (v) => setState(() => _query = v.trim().toLowerCase())),
          const SizedBox(height: 16),
          Row(children: [
            _tab('Completed', true),
            const SizedBox(width: 16),
            _tab('Ongoing', false),
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<MyCourse>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text('Could not load courses.'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snap.data!
                    .where((c) =>
                c.completed == _completed &&
                    c.title.toLowerCase().contains(_query))
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('No courses here yet'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _tile(items[i]),
                );
              },
            ),
          ),
        ]),
      ),
    ),
  );

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Widget _tile(MyCourse c) => Stack(clipBehavior: Clip.none, children: [
    _cardBody(c),
    if (c.completed)
      const Positioned(
          top: -8,
          right: 24,
          child: CircleAvatar(
              radius: 13,
              backgroundColor: Colors.green,
              child: Icon(Icons.check, color: Colors.white, size: 16))),
  ]);

  Widget _cardBody(MyCourse c) => GestureDetector(
    onTap: () => _open(LessonsScreen(course: c)),
    child: Container(
      height: 134,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: card,
      clipBehavior: Clip.antiAlias,
      child: Row(children: [
        SizedBox(
          width: 118,
          height: 134,
          child: c.thumbnail.isEmpty
              ? const ColoredBox(color: Colors.black)
              : Image.network(c.thumbnail,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(c.category, style: const TextStyle(color: orange, fontSize: 12)),
                Text(c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: navy, fontWeight: FontWeight.w700, fontSize: 16)),
                Text('★ ${c.rating}  |  ${c.durationText}',
                    style: const TextStyle(color: navy, fontSize: 11)),
                if (c.completed)
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: () => _open(CertificateScreen(course: c)),
                      child: const Text('VIEW CERTIFICATE',
                          style: TextStyle(
                              color: teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline)),
                    ),
                  )
                else
                  Row(children: [
                    Expanded(
                        child: LinearProgressIndicator(
                            value: c.progress,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(6),
                            backgroundColor: soft,
                            color: c.progress >= .7
                                ? teal
                                : c.progress >= .5
                                ? orange
                                : Colors.amber)),
                    const SizedBox(width: 10),
                    Text('${c.done}/${c.total}', style: const TextStyle(fontSize: 11)),
                  ]),
              ],
            ),
          ),
        ),
      ]),
    ),
  );
}