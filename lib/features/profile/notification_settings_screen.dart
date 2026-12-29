import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'profile_screen.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  // Label: design wali default value
  static const _items = {
    'Special Offers': true,
    'Sound': true,
    'Vibrate': false,
    'General Notification': true,
    'Promo & Discount': false,
    'Payment Options': true,
    'App Update': true,
    'New Service Available': false,
    'New Tips Available': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kBg, title: const Text('Notification')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDoc().snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Settings load nahi huin'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final saved = (snap.data!.data()?['notificationSettings']
          as Map<String, dynamic>?) ??
              {};
          return ListView(
            children: _items.entries
                .map((e) => SwitchListTile(
              title: Text(e.key,
                  style: const TextStyle(
                      color: kNavy, fontWeight: FontWeight.w700)),
              activeTrackColor: kBlue,
              value: saved[e.key] as bool? ?? e.value,
              onChanged: (v) => userDoc().set({
                'notificationSettings': {e.key: v}
              }, SetOptions(merge: true)),
            ))
                .toList(),
          );
        },
      ),
    );
  }
}