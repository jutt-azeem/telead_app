import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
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
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      // Day 02: yahan auth state check hoga
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    });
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

class _NextPlaceholder extends StatelessWidget {
  const _NextPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Onboarding (Day 02)', style: AppTheme.heading(24)),
      ),
    );
  }
}