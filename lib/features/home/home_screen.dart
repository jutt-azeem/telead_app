import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_service.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle,
                  size: 90, color: AppColors.primary),
              const SizedBox(height: 16),
              Text('Login Successful', style: AppTheme.heading(26)),
              const SizedBox(height: 8),
              Text('Home screen (Day 04)', style: AppTheme.body(16)),
              const SizedBox(height: 30),
              TextButton(
                onPressed: () async {
                  await AuthService().logout();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                  );
                },
                child: Text('Logout',
                    style: AppTheme.body(16, color: AppColors.primary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
