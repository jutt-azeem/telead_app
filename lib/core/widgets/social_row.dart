import 'package:flutter/material.dart';
import '../../features/auth/social_auth.dart';
import '../constants/app_colors.dart';
import '../theme/app_theme.dart';

class SocialRow extends StatelessWidget {
  const SocialRow({super.key});

  Widget _circle(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
        ),
        child: Icon(icon, color: color, size: 30),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Or Continue With',
            style: AppTheme.body(16, weight: FontWeight.w700)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _circle(Icons.g_mobiledata, Colors.red,
                    () => signInWithGoogle(context)),
            _circle(Icons.apple, Colors.black, () => appleComingSoon(context)),
          ],
        ),
      ],
    );
  }
}