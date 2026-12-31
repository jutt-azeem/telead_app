import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../home/home_screen.dart';

// Web client ID (google-services.json mein client_type 3)
const _serverClientId =
    '1094250363871-0tu9fu60ifkd0idrbodgeij7nj6vbqk0.apps.googleusercontent.com';

Future<void>? _googleInit;

/// Android par native account picker (browser nahi khulta).
Future<UserCredential> _google() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
  }
  await (_googleInit ??=
      GoogleSignIn.instance.initialize(serverClientId: _serverClientId));
  final account = await GoogleSignIn.instance.authenticate();
  return FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(idToken: account.authentication.idToken));
}

Future<void> signInWithGoogle(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  try {
    final result = await _google();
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