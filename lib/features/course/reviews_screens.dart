import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'course_widgets.dart';

Stream<List<Json>> reviewsOf(String courseId) => db
    .collection('reviews')
    .where('courseId', isEqualTo: courseId)
    .snapshots()
    .map(docs);

/// Screen 32
class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen(this.courseId, {super.key});
  final String courseId;
  @override
  State<ReviewsScreen> createState() => _ReviewsState();
}

class _ReviewsState extends State<ReviewsScreen> {
  static const names = ['Excellent', 'Good', 'Average', 'Below Average'];
  static const mins = [4.5, 3.5, 2.5, 0.0];
  int filter = 0;

  @override
  Widget build(BuildContext context) => Phone(Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('Reviews'), backgroundColor: kBg),
      body: Live<List<Json>>(reviewsOf(widget.courseId), (all) {
        final avg = all.isEmpty
            ? 0.0
            : all.fold<double>(0, (s, r) => s + (r['rating'] as num)) / all.length;
        final shown = all.where((r) {
          final v = r['rating'] as num;
          return v >= mins[filter] && (filter == 0 || v < mins[filter - 1]);
        }).toList();
        return ListView(padding: const EdgeInsets.all(20), children: [
          Center(child: Text(avg.toStringAsFixed(1), style: ts(40))),
          Center(child: Text('★' * avg.round(), style: ts(22, Colors.orange))),
          Center(child: Text('Based on ${all.length} Reviews')),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (var i = 0; i < names.length; i++)
                  Padding(
                      padding: const EdgeInsets.all(4),
                      child: ChoiceChip(
                          label: Text(names[i]),
                          selected: filter == i,
                          selectedColor: kTeal,
                          labelStyle: ts(13, filter == i ? Colors.white : kDark),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => filter = i))),
              ])),
          const SizedBox(height: 12),
          if (shown.isEmpty) const Center(child: Text('No reviews here yet')),
          for (final r in shown) Box(child: ReviewTile(r)),
        ]);
      }),
      bottomNavigationBar: BigButton(
          'Write a Review',
              () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => WriteReviewScreen(widget.courseId))))));
}

/// Screen 33
class WriteReviewScreen extends StatefulWidget {
  const WriteReviewScreen(this.courseId, {super.key});
  final String courseId;
  @override
  State<WriteReviewScreen> createState() => _WriteState();
}

class _WriteState extends State<WriteReviewScreen> {
  final text = TextEditingController();
  int stars = 0;
  bool busy = false;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void say(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> submit() async {
    if (stars == 0 || text.text.trim().isEmpty) {
      say('Add a rating and a comment');
      return;
    }
    setState(() => busy = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final profile = (await db.doc('users/${user.uid}').get()).data();
      final id = '${user.uid}_${widget.courseId}'; // one review per user
      await db.doc('reviews/$id').set({
        'reviewId': id,
        'courseId': widget.courseId,
        'userId': user.uid,
        'userName': profile?['fullName'] ?? user.displayName ?? 'Student',
        'userAvatar': profile?['avatarUrl'] ?? '',
        'rating': stars,
        'comment': text.text.trim(),
        'createdAt': DateTime.now(),
      });
      if (mounted) {
        say('Review submitted');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        say('Failed: $e');
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Phone(Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('Write a Review'), backgroundColor: kBg),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Live<Json>(
            db.doc('courses/${widget.courseId}').snapshots().map((d) => d.data() ?? {}),
                (c) => Box(
                child: Row(children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(c['thumbnailUrl'] ?? '',
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(width: 90, height: 90, color: Colors.black))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c['category'] ?? '', style: ts(12, kOrange)),
                        Text(c['title'] ?? '', style: ts(16)),
                      ])),
                ]))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
                onPressed: () => setState(() => stars = i),
                icon: Icon(i <= stars ? Icons.star : Icons.star_border,
                    color: Colors.orange, size: 32)),
        ]),
        Text('Add Photo (or) Video', style: ts(18)),
        const SizedBox(height: 10),
        InkWell(
            onTap: () => say('Upload is not available yet'),
            child: Box(
                pad: 28,
                child: Column(children: [
                  const Icon(Icons.cloud_upload, color: kTeal, size: 56),
                  Text('Click here to Upload', style: ts(14)),
                ]))),
        Text('Write your Review', style: ts(18)),
        const SizedBox(height: 10),
        Box(
            child: TextField(
                controller: text,
                maxLength: 250,
                maxLines: 6,
                decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Would you like to write anything about this course?'))),
      ]),
      bottomNavigationBar: BigButton('Submit Review', busy ? null : submit)));
}