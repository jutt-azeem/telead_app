import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'profile_screen.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const _languages = [
    'English (US)', 'English (UK)', 'Arabic', 'Hindi', 'Bengali', 'Deutsch',
    'Italian', 'Korean', 'Francais', 'Russian', 'Polish', 'Spanish',
    'Mandarin',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kBg, title: const Text('Language')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDoc().snapshots(),
        builder: (context, snap) {
          var selected = snap.data?.data()?['language'] ?? 'English (US)';
          if (selected == 'English') selected = 'English (US)';
          return ListView(
            children: _languages
                .map((l) => CheckboxListTile(
              title: Text(l,
                  style: const TextStyle(
                      color: kNavy, fontWeight: FontWeight.w700)),
              activeColor: kTeal,
              value: l == selected,
              onChanged: (_) => userDoc()
                  .set({'language': l}, SetOptions(merge: true)),
            ))
                .toList(),
          );
        },
      ),
    );
  }
}