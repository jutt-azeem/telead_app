import 'package:flutter/material.dart';

import 'profile_screen.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  Widget _section(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.w600, color: kNavy)),
      const SizedBox(height: 10),
      Text(body, style: const TextStyle(height: 1.5)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
          backgroundColor: kBg, title: const Text('Terms & Conditions')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _section('Condition & Attending',
            'Courses are for your personal learning. Attend lessons in order; '
                'a certificate is issued after you complete all lessons.'),
        _section('Terms of Use',
            'Keep your account and PIN private. Do not copy or share course '
                'videos or materials without permission.'),
      ]),
    );
  }
}