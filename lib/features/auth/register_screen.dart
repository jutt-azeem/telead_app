import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/arrow_button.dart';
import '../../core/widgets/social_row.dart';
import 'fill_profile_screen.dart';
import 'auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();
  bool _hide = true;
  bool _agree = true;
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    if (_password.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }
    if (!_agree) {
      setState(() => _error = 'Please agree to Terms & Conditions.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await _auth.register(email, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    // Day 03: yahan Fill Profile screen aayegi
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const FillProfileScreen()),
          (_) => false,
    );
  }

  InputDecoration _field(String hint, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTheme.body(15, color: const Color(0xFFB4BDC4)),
      prefixIcon: Icon(icon, color: const Color(0xFFB4BDC4)),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Image.asset(
                  'assets/images/logo.jpg',
                  height: 90,
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.play_circle_fill,
                      size: 70,
                      color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 30),
              Text('Getting Started.!', style: AppTheme.heading(30)),
              const SizedBox(height: 8),
              Text('Create an Account to Continue your all Courses',
                  style: AppTheme.body(15)),
              const SizedBox(height: 30),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: _field('Email', Icons.email_outlined),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _password,
                obscureText: _hide,
                decoration: _field(
                  'Password',
                  Icons.lock_outline,
                  suffix: IconButton(
                    icon: Icon(
                        _hide ? Icons.visibility_off : Icons.visibility,
                        color: const Color(0xFFB4BDC4)),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _agree,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _agree = v ?? false),
                  ),
                  Expanded(
                    child: Text('Agree to Terms & Conditions',
                        style: AppTheme.body(14)),
                  ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!,
                      style: AppTheme.body(14, color: Colors.red)),
                ),
              const SizedBox(height: 24),
              ArrowButton(
                  text: 'Sign Up',
                  center: true,
                  loading: _loading,
                  onTap: _register),
              const SizedBox(height: 24),
              const Center(child: SocialRow()),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already have an Account? ',
                      style: AppTheme.body(14)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen())),
                    child: Text('SIGN IN',
                        style: AppTheme.body(14,
                            color: AppColors.primary,
                            weight: FontWeight.w800)
                            .copyWith(decoration: TextDecoration.underline)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}