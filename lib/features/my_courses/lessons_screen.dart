import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'enrollment_repository.dart';
import 'certificate_screen.dart';
import 'ui.dart';

/// Screens 37 (completed course) and 40 (ongoing course)
class LessonsScreen extends StatefulWidget {
  final MyCourse course;
  const LessonsScreen({super.key, required this.course});
  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  final _repo = EnrollmentRepository();
  late final _lessons = _repo.lessons(widget.course.courseId);
  late final _done = _repo.completedIds(widget.course.courseId);
  String _query = '';

  // TODO Day 9: open the video player here and mark complete when it ends.
  Future<void> _play(Lesson lesson, List<Lesson> all) async {
    try {
      await _repo.completeLesson(widget.course.courseId, lesson.id, all);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Progress not saved: $e')));
      }
    }
  }

  int _mins(Lesson l) => int.tryParse(l.duration.split(' ').first) ?? 0;

  TextStyle _jost(Color c, [double size = 16]) =>
      GoogleFonts.jost(color: c, fontSize: size, fontWeight: FontWeight.w600);

  @override
  Widget build(BuildContext context) => PhoneFrame(
    child: StreamBuilder<List<Lesson>>(
      stream: _lessons,
      builder: (context, l) => StreamBuilder<Set<String>>(
        stream: _done,
        builder: (context, d) {
          if (!l.hasData || !d.hasData) {
            return Scaffold(
                backgroundColor: bg,
                appBar: appBar('My Courses'),
                body: Center(
                    child: l.hasError || d.hasError
                        ? const Text('Could not load lessons')
                        : const CircularProgressIndicator()));
          }
          return _content(l.data!, d.data!);
        },
      ),
    ),
  );

  Widget _content(List<Lesson> all, Set<String> done) {
    final finished = all.isNotEmpty && all.every((l) => done.contains(l.id));
    final next = all.indexWhere((l) => !done.contains(l.id));
    final sections = all.map((l) => l.section).toSet().toList();
    final rows = <Widget>[];
    String? current;
    for (var i = 0; i < all.length; i++) {
      final l = all[i];
      if (!l.title.toLowerCase().contains(_query)) continue;
      if (current != l.section) {
        current = l.section;
        final total = all
            .where((x) => x.section == l.section)
            .fold(0, (sum, x) => sum + _mins(x));
        final number = '${sections.indexOf(l.section) + 1}'.padLeft(2, '0');
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Row(children: [
            Text('Section $number - ', style: _jost(navy)),
            Expanded(child: Text(l.section, style: _jost(blue))),
            Text('$total Mins', style: _jost(blue, 13)),
          ]),
        ));
      }
      // sequential unlock (FR-04)
      final open = i == 0 || done.contains(l.id) || done.contains(all[i - 1].id);
      final ticked = !finished && done.contains(l.id);
      rows.add(ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        onTap: open ? () => _play(l, all) : null,
        leading: CircleAvatar(
            radius: 23,
            backgroundColor: soft,
            child: Text('${i + 1}'.padLeft(2, '0'), style: _jost(navy, 14))),
        title: Text(l.title,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: _jost(navy)),
        subtitle: Text(l.duration, style: const TextStyle(fontSize: 12)),
        trailing: Icon(
            ticked
                ? Icons.check_circle
                : open
                ? Icons.play_circle
                : Icons.lock_outline,
            color: ticked ? teal : open ? blue : navy),
      ));
      rows.add(const Divider(height: 1, color: soft));
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: appBar('My Courses'),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        SearchBox(
            hint: finished ? widget.course.title : 'Search for ...',
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase())),
        const SizedBox(height: 20),
        Container(
            decoration: card,
            child: Material(
                type: MaterialType.transparency,
                child: Column(children: rows))),
      ]),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(24),
        child: Row(children: [
          if (finished) ...[
            InkWell(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CertificateScreen(course: widget.course))),
              child: Container(
                  width: 90,
                  height: 58,
                  decoration: BoxDecoration(
                      color: soft,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFFD3DEE9), width: 2)),
                  child: const Icon(Icons.card_membership, color: teal, size: 32)),
            ),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: BigButton(
                finished ? 'Start Course Again' : 'Continue Courses',
                all.isEmpty ? null : () => _play(all[finished ? 0 : next], all)),
          ),
        ]),
      ),
    );
  }
}