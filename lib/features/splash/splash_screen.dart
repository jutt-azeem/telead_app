import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../auth/biometric_lock.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _openNext();
  }

  Future<void> _openNext() async {
    await Future.delayed(const Duration(seconds: 2));
    // Firebase se pata karo ke user pehle se login hai ya nahi
    final user = await FirebaseAuth.instance.authStateChanges().first;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => user == null
            ? const OnboardingScreen()
            : const BiometricLock(child: HomeScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Container(
          width: width * 0.8,
          height: width * 0.8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
                color: AppColors.white.withOpacity(0.9), width: 2),
          ),
          alignment: Alignment.center,
          child: Image.asset(
            'assets/images/logo.jpg',
            width: width * 0.45,
            errorBuilder: (_, __, ___) => const Icon(
                Icons.play_circle_fill, size: 90, color: AppColors.white),
          ),
        ),
      ),
    );
  }
}