import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/arrow_button.dart';
import '../../core/widgets/num_pad.dart';
import 'fingerprint_screen.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  String _pin = '';
  bool _loading = false;
  final _storage = const FlutterSecureStorage();

  void _onDigit(String d) {
    if (_pin.length < 4) setState(() => _pin += d);
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  Future<void> _continue() async {
    if (_pin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a 4-digit PIN')));
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _loading = true);
    try {
      // PIN seedha save nahi hota, hash karke save hota hai
      final hash =
      sha256.convert(utf8.encode('$_pin${user.uid}')).toString();
      try {
        await _storage.write(key: 'pin_hash', value: hash);
      } catch (_) {}
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({'pinHash': hash}, SetOptions(merge: true));
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FingerprintScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _box(int i) {
    final filled = i < _pin.length;
    final isLast = i == _pin.length - 1;
    final text = !filled ? '' : (isLast ? _pin[i] : '*');
    final active = i == _pin.length || (isLast && _pin.length == 4);
    return Container(
      width: 70,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active ? const Color(0xFFD5D5D5) : Colors.transparent,
          width: 2,
        ),
      ),
      child: Text(text, style: AppTheme.heading(28, color: AppColors.body)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: const Icon(Icons.arrow_back,
                        color: AppColors.title, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Text('Create New Pin', style: AppTheme.heading(22)),
                ],
              ),
            ),
            const Spacer(),
            Text('Add a Pin Number to Make Your Account\nmore Secure',
                textAlign: TextAlign.center, style: AppTheme.body(17)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                4,
                    (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: _box(i),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _loading
                  ? const CircularProgressIndicator()
                  : ArrowButton(text: 'Continue', onTap: _continue),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: NumPad(onDigit: _onDigit, onBackspace: _onBackspace),
            ),
          ],
        ),
      ),
    );
  }
}