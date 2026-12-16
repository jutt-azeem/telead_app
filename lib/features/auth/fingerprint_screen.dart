import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/arrow_button.dart';
import '../../core/widgets/congrats_dialog.dart';
import '../home/home_screen.dart';

class FingerprintScreen extends StatefulWidget {
  const FingerprintScreen({super.key});

  @override
  State<FingerprintScreen> createState() => _FingerprintScreenState();
}

class _FingerprintScreenState extends State<FingerprintScreen> {
  final _auth = LocalAuthentication();
  bool _loading = false;

  void _next() {
    CongratsDialog.show(
      context,
      icon: Icons.person_rounded,
      title: 'Congratulations',
      message:
      'Your Account is Ready to Use. You will be\nredirected to the Home Page in a Few\nSeconds..',
      onDone: () {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
              (_) => false,
        );
      },
    );
  }

  Future<void> _enable() async {
    setState(() => _loading = true);
    try {
      bool ok = false;
      if (!kIsWeb) {
        final supported = await _auth.isDeviceSupported();
        if (supported) {
          ok = await _auth.authenticate(
            localizedReason: 'Scan your fingerprint to enable biometric login',
          );
        }
      }
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Fingerprint not available on this device')));
        return;
      }
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({'biometricEnabled': true}, SetOptions(merge: true));
      }
      if (!mounted) return;
      _next();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: const Icon(Icons.arrow_back,
                        color: AppColors.title, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Text('Set Your Fingerprint', style: AppTheme.heading(22)),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Add a Fingerprint to Make Your Account\nmore Secure',
                textAlign: TextAlign.center,
                style: AppTheme.body(17),
              ),
              const Spacer(),
              const Icon(Icons.fingerprint,
                  size: 160, color: AppColors.primary),
              const SizedBox(height: 24),
              Text(
                'Please put your finger on the\nfingerprint scanner to get started.',
                textAlign: TextAlign.center,
                style: AppTheme.body(16),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _next,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(60),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        side: const BorderSide(color: AppColors.primary),
                      ),
                      child: const Text('Skip'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : ArrowButton(text: 'Continue', onTap: _enable),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}