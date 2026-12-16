import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/arrow_button.dart';
import '../../core/widgets/social_row.dart';
import 'auth_service.dart';
import 'register_screen.dart';

import 'forgot_password_screen.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();
  bool _hide = true;
  bool _remember = false;
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter email and password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await _auth.login(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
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
              Text("Let's Sign In.!", style: AppTheme.heading(30)),
              const SizedBox(height: 8),
              Text('Login to Your Account to Continue your Courses',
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
                    value: _remember,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _remember = v ?? false),
                  ),
                  Text('Remember Me', style: AppTheme.body(14)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                    },
                    child: Text('Forgot Password?',
                        style: AppTheme.body(14, color: AppColors.primary)),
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
              text: 'Sign In',
              center: true,
              loading: _loading,
              onTap: _login),
              const SizedBox(height: 24),
              const Center(child: SocialRow()),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an Account? ", style: AppTheme.body(14)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegisterScreen())),
                    child: Text('SIGN UP',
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
