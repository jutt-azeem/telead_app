import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const kBlue = Color(0xFF0961F6), kBg = Color(0xFFF6F9FF), kDark = Color(0xFF202244);
const kOrange = Color(0xFFFF6B00), kTeal = Color(0xFF167F71), kTint = Color(0xFFE8F1FF);
final db = FirebaseFirestore.instance;
typedef Json = Map<String, dynamic>;

TextStyle ts(double s, [Color c = kDark, FontWeight w = FontWeight.w700]) =>
    TextStyle(fontSize: s, color: c, fontWeight: w);

class Live<T> extends StatelessWidget {
  const Live(this.stream, this.builder, {super.key});
  final Stream<T> stream;
  final Widget Function(T) builder;
  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
      stream: stream,
      builder: (_, s) {
        if (s.hasError) return Center(heightFactor: 1, child: Text('Error: ${s.error}'));
        if (!s.hasData) return const Center(heightFactor: 1, child: CircularProgressIndicator());
        return builder(s.data as T);
      });
}

class Box extends StatelessWidget {
  const Box({super.key, required this.child, this.pad = 16});
  final Widget child;
  final double pad;
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 10)]),
      child: child);
}

class BigButton extends StatelessWidget {
  const BigButton(this.label, this.onTap, {super.key});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => SafeArea(
      child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: kBlue, minimumSize: const Size.fromHeight(56)),
              onPressed: onTap,
              child: Row(children: [
                Expanded(
                    child: Text(label,
                        textAlign: TextAlign.center, style: ts(17, Colors.white))),
                const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.arrow_forward, color: kBlue)),
              ]))));
}

Widget avatar(String? url, double r) => CircleAvatar(
    radius: r,
    backgroundColor: kTint,
    backgroundImage: (url ?? '').isEmpty ? null : NetworkImage(url!),
    child: (url ?? '').isEmpty ? const Icon(Icons.person) : null);

class Tabs extends StatelessWidget {
  const Tabs(this.labels, this.index, this.onTap, {super.key});
  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => Row(children: [
    for (var i = 0; i < labels.length; i++)
      Expanded(
          child: InkWell(
              onTap: () => onTap(i),
              child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  color: i == index ? kBg : kTint,
                  child: Text(labels[i], style: ts(15))))),
  ]);
}

class ReviewTile extends StatelessWidget {
  const ReviewTile(this.r, {super.key});
  final Json r;
  String get ago {
    final t = r['createdAt'];
    if (t is! Timestamp) return '';
    final d = DateTime.now().difference(t.toDate()).inDays;
    return d < 7 ? '$d Days Ago' : '${d ~/ 7} Weeks Ago';
  }

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        avatar(r['userAvatar'], 24),
        const SizedBox(width: 12),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r['userName'] ?? 'Student', style: ts(16))),
                Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                        color: kTint,
                        border: Border.all(color: const Color(0xFF4D81E5), width: 2),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('★ ${r['rating'] ?? 0}', style: ts(12))),
              ]),
              const SizedBox(height: 6),
              Text(r['comment'] ?? '', style: ts(13, const Color(0xFF545454))),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.favorite, color: Colors.red, size: 18),
                Text('  ${r['likes'] ?? 0}      $ago', style: ts(12)),
              ]),
            ])),
      ]));
}

/// Keeps a phone-sized layout in a wide browser window.
class Phone extends StatelessWidget {
  const Phone(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => ColoredBox(
      color: kBg,
      child: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430), child: child)));
}

List<Json> docs(QuerySnapshot<Json> q) => q.docs.map((d) => d.data()).toList();