import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/arrow_button.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'social_auth.dart';

class LetsYouInScreen extends StatelessWidget {
  const LetsYouInScreen({super.key});

  Widget _social(
      IconData icon, Color color, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Color(0x14000000), blurRadius: 8)
                ],
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            SizedBox(width: 200, child: Text(text, style: AppTheme.body(18))),
          ],
        ),
      ),
    );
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
              const Spacer(flex: 3),
              Text("Let's you in", style: AppTheme.heading(30)),
              const SizedBox(height: 30),
              _social(Icons.g_mobiledata, Colors.red, 'Continue with Google',
                      () => signInWithGoogle(context)),
              _social(Icons.apple, Colors.black, 'Continue with Apple',
                      () => appleComingSoon(context)),
              const SizedBox(height: 30),
              Text('( Or )', style: AppTheme.body(18)),
              const SizedBox(height: 30),
              ArrowButton(
                text: 'Sign In with Your Account',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen())),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an Account? ", style: AppTheme.body(16)),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegisterScreen())),
                    child: Text(
                      'SIGN UP',
                      style: AppTheme.body(16,
                          color: AppColors.primary,
                          weight: FontWeight.w800)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}