import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/arrow_button.dart';
import 'verify_code_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  String _method = 'email';
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _continue() async {
    if (_method == 'sms') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const VerifyCodeScreen()));
      return;
    }
    final email = _email.text.trim();
    if (email.isEmpty) {
      _message('Enter your email');
      return;
    }
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      _message('Reset link sent. Check your email.');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _message(e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _card(String value, String label, IconData icon) {
    return GestureDetector(
      onTap: () => setState(() => _method = value),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _method == value ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 32),
            const SizedBox(width: 16),
            Text(label, style: AppTheme.heading(18)),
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
        child: SingleChildScrollView(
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
                  Text('Forgot Password', style: AppTheme.heading(22)),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Select which contact details should we\nuse to reset your password',
                textAlign: TextAlign.center,
                style: AppTheme.body(16),
              ),
              const SizedBox(height: 32),
              _card('sms', 'Via SMS', Icons.sms_outlined),
              const SizedBox(height: 16),
              _card('email', 'Via Email', Icons.mail_outline),
              if (_method == 'email') ...[
                const SizedBox(height: 24),
                AppTextField(
                  hint: 'Email',
                  icon: Icons.mail_outline,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
              const SizedBox(height: 32),
              _loading
                  ? const CircularProgressIndicator()
                  : ArrowButton(text: 'Continue', onTap: _continue),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}