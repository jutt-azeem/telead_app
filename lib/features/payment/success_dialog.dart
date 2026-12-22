import 'dart:math';

import 'package:flutter/material.dart';
import '../course/course_widgets.dart';

const _teal = Color(0xFF167F71);
const _blue = Color(0xFF0961F6);

/// Screen 35: returns true when the user taps "E - Receipt".
Future<bool?> showSuccessDialog(BuildContext context) => showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (d) => Dialog(
        backgroundColor: const Color(0xFFF6F9FF),
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
        child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const _Celebration(),
              const SizedBox(height: 8),
              Text('Congratulations', style: ts(24)),
              const SizedBox(height: 12),
              const Text(
                  'Your payment was successful.\nYou can now start the course.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 15)),
              const SizedBox(height: 16),
              TextButton(
                  onPressed: () => Navigator.pop(d),
                  child: const Text('Watch the Course',
                      style: TextStyle(
                          color: _teal,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: _teal))),
              const SizedBox(height: 12),
              InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: () => Navigator.pop(d, true),
                  child: Container(
                      padding: const EdgeInsets.fromLTRB(28, 6, 6, 6),
                      decoration: BoxDecoration(
                          color: _blue,
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x330961F6),
                                blurRadius: 12,
                                offset: Offset(0, 6))
                          ]),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Text('E - Receipt',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 28),
                        Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle),
                            child: const Icon(Icons.arrow_forward,
                                color: _blue)),
                      ]))),
            ]))));

class _Celebration extends StatelessWidget {
  const _Celebration();

  Widget dot(Color c, double s) => Container(
      width: s,
      height: s,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle));

  Widget star(Color c, double s) => Icon(Icons.star_rounded, color: c, size: s);

  Widget triangle(Color c, double s) => Transform.rotate(
      angle: -pi / 2, child: Icon(Icons.play_arrow_rounded, color: c, size: s));

  Widget line(Color c) => Transform.rotate(
      angle: -0.8, child: Container(width: 34, height: 3, color: c));

  @override
  Widget build(BuildContext context) => SizedBox(
      width: 240,
      height: 190,
      child: Stack(alignment: Alignment.center, children: [
        Positioned(top: 8, left: 70, child: line(Colors.black)),
        Positioned(top: 18, left: 92, child: line(_teal)),
        Positioned(top: 4, right: 62, child: star(Colors.amber, 24)),
        Positioned(top: 50, left: 28, child: dot(Colors.deepOrange, 18)),
        Positioned(top: 62, right: 52, child: dot(Colors.brown.shade800, 18)),
        Positioned(top: 86, right: 24, child: triangle(_teal, 26)),
        Positioned(top: 110, left: 18, child: star(Colors.red, 28)),
        Positioned(top: 134, left: 56, child: dot(_teal, 12)),
        Positioned(bottom: 6, left: 70, child: triangle(Colors.indigo, 26)),
        Positioned(
            top: 40,
            child: Row(children: [
              star(Colors.amber, 52),
              star(Colors.amber, 58),
              star(Colors.amber, 52),
            ])),
        const Positioned(
            top: 92,
            child: Stack(alignment: Alignment.center, children: [
              Icon(Icons.shield_rounded, color: Color(0xFF2BC0A5), size: 84),
              Icon(Icons.check_rounded, color: Colors.white, size: 44),
            ])),
      ]));
}