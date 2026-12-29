import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import 'profile_screen.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  Future<void> _set(String key, bool value) =>
      userDoc().set({key: value}, SetOptions(merge: true));

  void _show(ScaffoldMessengerState m, String text) =>
      m.showSnackBar(SnackBar(content: Text(text)));

  /// Biometric on karne se pehle fingerprint / face verify hota hai.
  Future<void> _biometric(BuildContext context, String key, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!on) return _set(key, false);
    try {
      final auth = LocalAuthentication();
      if (!await auth.isDeviceSupported()) {
        return _show(messenger, 'Is device par biometric available nahi');
      }
      if (await auth.authenticate(localizedReason: 'Apni identity verify karein')) {
        await _set(key, true);
      }
    } catch (e) {
      _show(messenger, 'Biometric failed: $e');
    }
  }

  Future<void> _resetPassword(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final email = FirebaseAuth.instance.currentUser!.email!;
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _show(messenger, 'Password reset email bhej di: $email');
    } catch (e) {
      _show(messenger, 'Email nahi gayi: $e');
    }
  }

  Widget _switch(String title, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        title: Text(title,
            style:
            const TextStyle(color: kNavy, fontWeight: FontWeight.w700)),
        activeTrackColor: kBlue,
        value: value,
        onChanged: onChanged,
      );

  @override
  Widget build(BuildContext context) {
    void soon() => _show(ScaffoldMessenger.of(context), 'Coming soon');
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(backgroundColor: kBg, title: const Text('Security')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDoc().snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final d = snap.data!.data() ?? {};
          return ListView(padding: const EdgeInsets.all(12), children: [
            _switch('Remember Me', d['rememberMe'] ?? true,
                    (v) => _set('rememberMe', v)),
            _switch('Biometric ID', d['biometricEnabled'] ?? false,
                    (v) => _biometric(context, 'biometricEnabled', v)),
            _switch('Face ID', d['faceIdEnabled'] ?? false,
                    (v) => _biometric(context, 'faceIdEnabled', v)),
            ListTile(
              title: const Text('Google Authenticator',
                  style:
                  TextStyle(color: kNavy, fontWeight: FontWeight.w700)),
              trailing: const Icon(Icons.chevron_right),
              onTap: soon,
            ),
            const SizedBox(height: 40),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56)),
              onPressed: soon,
              child: const Text('Change PIN'),
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: kBlue,
                  minimumSize: const Size.fromHeight(56)),
              onPressed: () => _resetPassword(context),
              child: const Text('Change Password'),
            ),
          ]);
        },
      ),
    );
  }
}