import 'package:flutter/material.dart';
import '../../core/widgets/arrow_button.dart';
import '../../core/widgets/congrats_dialog.dart';
import '../../core/widgets/num_pad.dart';

// Demo screens: asli SMS nahi jata, password change nahi hota
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  String _code = '';

  void _verify() {
    if (_code != '1234') {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo code is 1234')));
      setState(() => _code = '');
      return;
    }
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const NewPasswordScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('Enter the 4-digit code (demo: 1234)'),
            const SizedBox(height: 24),
            Text(_code.padRight(4, '-'),
                style: const TextStyle(fontSize: 40, letterSpacing: 16)),
            const SizedBox(height: 24),
            ArrowButton(text: 'Verify', onTap: _verify),
            const SizedBox(height: 24),
            NumPad(
              onDigit: (d) {
                if (_code.length < 4) setState(() => _code += d);
              },
              onBackspace: () {
                if (_code.isNotEmpty) {
                  setState(() => _code = _code.substring(0, _code.length - 1));
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    if (_password.text.length < 6 || _password.text != _confirm.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Use 6+ characters and make both match')));
      return;
    }
    final navigator = Navigator.of(context);
    CongratsDialog.show(
      context,
      icon: Icons.verified_user_rounded,
      image: 'assets/images/congrats_lock.png',
      title: 'Congratulations',
      message: 'Demo complete. Use Via Email to reset your real password.',
      onDone: () => navigator.popUntil((route) => route.isFirst),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirm,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm Password'),
            ),
            const SizedBox(height: 32),
            ArrowButton(text: 'Continue', onTap: _save),
          ],
        ),
      ),
    );
  }
}