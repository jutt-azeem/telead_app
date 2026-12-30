import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../home/home_screen.dart';

Future<void> signInWithGoogle(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  try {
    final result = await FirebaseAuth.instance
        .signInWithProvider(GoogleAuthProvider());
    final user = result.user!;
    if (result.additionalUserInfo?.isNewUser ?? false) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'fullName': user.displayName ?? 'Student',
        'email': user.email ?? '',
      }, SetOptions(merge: true));
    }
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
    );
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Google sign-in failed: $e')));
  }
}

void appleComingSoon(BuildContext context) => ScaffoldMessenger.of(context)
    .showSnackBar(const SnackBar(content: Text('Apple Sign-In coming soon')));