import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'login_screen.dart';

class BiometricLock extends StatefulWidget {
  final Widget child;
  const BiometricLock({super.key, required this.child});

  @override
  State<BiometricLock> createState() => _BiometricLockState();
}

class _BiometricLockState extends State<BiometricLock> {
  bool _unlocked = kIsWeb; // Chrome par fingerprint nahi hota

  @override
  void initState() {
    super.initState();
    if (!_unlocked) _unlock();
  }

  Future<void> _unlock() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      var ok = doc.data()?['biometricEnabled'] != true;
      if (!ok) {
        ok = await LocalAuthentication()
            .authenticate(localizedReason: 'Unlock the app');
      }
      if (mounted && ok) setState(() => _unlocked = true);
    } catch (_) {
      // Cancel ya error: app locked rehti hai
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return widget.child;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fingerprint, size: 120),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _unlock, child: const Text('Unlock')),
            TextButton(onPressed: _logout, child: const Text('Log out')),
          ],
        ),
      ),
    );
  }
}