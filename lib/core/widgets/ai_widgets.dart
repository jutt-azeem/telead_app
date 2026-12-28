// lib/core/widgets/ai_widgets.dart
import 'package:flutter/material.dart';
import '../data/ai_service.dart';

const _blue = Color(0xFF0961F6);
typedef CourseTap = void Function(Course course);

Widget _tile(Course c, CourseTap onTap) => ListTile(
  onTap: () => onTap(c),
  contentPadding: EdgeInsets.zero,
  leading: ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.network('${c['thumbnailUrl'] ?? ''}',
        width: 64, height: 64, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Container(width: 64, height: 64, color: Colors.black12)),
  ),
  title: Text('${c['title'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
  subtitle: Text('${c['category'] ?? ''}  ★ ${c['rating'] ?? '-'}'),
  trailing: Text('\$${c['price'] ?? 0}',
      style: const TextStyle(color: _blue, fontWeight: FontWeight.bold)),
);

Widget _list(Future<List<Course>> future, CourseTap onTap) => FutureBuilder<List<Course>>(
  future: future,
  builder: (_, s) {
    if (s.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (s.hasError) return const Text('Courses load nahi huay. Internet check karein.');
    if (s.data!.isEmpty) return const Text('Koi course nahi mila.');
    return Column(children: [for (final c in s.data!.take(3)) _tile(c, onTap)]);
  },
);

/// Home screen par
class RecommendedCourses extends StatefulWidget {
  final CourseTap onTap;
  const RecommendedCourses({super.key, required this.onTap});
  @override
  State<RecommendedCourses> createState() => _RecommendedState();
}

class _RecommendedState extends State<RecommendedCourses> {
  late final _future = AiService().recommendations();
  @override
  Widget build(BuildContext context) => _list(_future, widget.onTap);
}

/// Search screen par
class SmartSearch extends StatefulWidget {
  final CourseTap onTap;
  const SmartSearch({super.key, required this.onTap});
  @override
  State<SmartSearch> createState() => _SmartSearchState();
}

class _SmartSearchState extends State<SmartSearch> {
  Future<List<Course>>? _future;

  @override
  Widget build(BuildContext context) => Column(children: [
    TextField(
      textInputAction: TextInputAction.search,
      onSubmitted: (v) {
        if (v.trim().isEmpty) return;
        setState(() {
          _future = AiService().search(v.trim());
        });
      },
      decoration: InputDecoration(
        hintText: 'e.g. beginner UI design under \$30',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    ),
    const SizedBox(height: 16),
    if (_future != null) _list(_future!, widget.onTap),
  ]);
}

/// Video screen se call karein
void showAiSummary(BuildContext context,
    {required String courseId, required String lessonId, required String transcript}) {
  final future = AiService().summarize(courseId, lessonId, transcript);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.7,
      child: FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (_, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return const Center(child: Text('Summary abhi available nahi. Dobara try karein.'));
          }
          final points = s.data!['key_takeaways'] as List? ?? [];
          final quiz = s.data!['quick_quiz'] as List? ?? [];
          return ListView(padding: const EdgeInsets.all(20), children: [
            const Text('AI Lesson Summary',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            for (final p in points)
              ListTile(leading: const Icon(Icons.check_circle, color: _blue), title: Text('$p')),
            if (quiz.isNotEmpty)
              const Text('Quick Quiz', style: TextStyle(fontWeight: FontWeight.bold)),
            for (final q in quiz)
              ExpansionTile(title: Text('${q['q']}'), children: [
                for (var i = 0; i < (q['options'] as List).length; i++)
                  _QuizOption('${q['options'][i]}', i == q['answer']),
              ]),
          ]);
        },
      ),
    ),
  );
}

class _QuizOption extends StatefulWidget {
  final String text;
  final bool correct;
  const _QuizOption(this.text, this.correct);
  @override
  State<_QuizOption> createState() => _QuizOptionState();
}

class _QuizOptionState extends State<_QuizOption> {
  bool tapped = false;
  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(widget.text),
    onTap: () => setState(() => tapped = true),
    trailing: !tapped
        ? null
        : Icon(widget.correct ? Icons.check : Icons.close,
        color: widget.correct ? Colors.green : Colors.red),
  );
}