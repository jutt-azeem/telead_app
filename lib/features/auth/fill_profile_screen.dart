import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/arrow_button.dart';
import 'create_pin_screen.dart';

class FillProfileScreen extends StatefulWidget {
  const FillProfileScreen({super.key});

  @override
  State<FillProfileScreen> createState() => _FillProfileScreenState();
}

class _FillProfileScreenState extends State<FillProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _nick = TextEditingController();
  final _dob = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  String? _gender;
  DateTime? _dobDate;
  Uint8List? _photo;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _email.text = FirebaseAuth.instance.currentUser?.email ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _nick.dispose();
    _dob.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  // Gallery se photo chunna (choti size mein, taake Firestore mein aa jaye)
  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 500000) {
        _message('Photo is too large. Choose a smaller one.');
        return;
      }
      setState(() => _photo = bytes);
    } catch (e) {
      if (!mounted) return;
      _message('Error: $e');
    }
  }

  Future<void> _pickDob() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (d != null) {
      _dobDate = d;
      _dob.text = '${d.day}/${d.month}/${d.year}';
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _loading = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'fullName': _name.text.trim(),
        'nickname': _nick.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
        'dob': _dobDate == null ? null : Timestamp.fromDate(_dobDate!),
        'gender': _gender,
        if (_photo != null) 'photoBase64': base64Encode(_photo!),
        'biometricEnabled': false,
        'interests': [],
        'language': 'English',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreatePinScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      _message('Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _avatar() {
    return GestureDetector(
      onTap: _pickPhoto,
      child: Stack(
        children: [
          ClipOval(
            child: Container(
              width: 100,
              height: 100,
              color: Colors.white,
              child: _photo != null
                  ? Image.memory(_photo!, fit: BoxFit.cover)
                  : Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset('assets/images/logo.jpg',
                    fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                  color: Color(0xFF167F71), shape: BoxShape.circle),
              child: const Icon(Icons.edit_outlined,
                  color: Colors.white, size: 18),
            ),
          ),
        ],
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
          child: Form(
            key: _formKey,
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
                    Text('Fill Your Profile', style: AppTheme.heading(22)),
                  ],
                ),
                const SizedBox(height: 32),
                _avatar(),
                const SizedBox(height: 32),
                AppTextField(
                    hint: 'Full Name',
                    controller: _name,
                    validator: _required),
                const SizedBox(height: 16),
                AppTextField(
                    hint: 'Nick Name',
                    controller: _nick,
                    validator: _required),
                const SizedBox(height: 16),
                AppTextField(
                  hint: 'Date of Birth',
                  icon: Icons.calendar_today_outlined,
                  controller: _dob,
                  readOnly: true,
                  onTap: _pickDob,
                  validator: _required,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  hint: 'Email',
                  icon: Icons.mail_outline,
                  controller: _email,
                  readOnly: true,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  hint: 'Phone Number',
                  icon: Icons.phone_outlined,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  validator: _required,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _gender,
                  hint: Text('Gender', style: AppTheme.body(16)),
                  items: const ['Male', 'Female', 'Other']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _gender = v),
                  validator: (v) => v == null ? 'Required' : null,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                _loading
                    ? const CircularProgressIndicator()
                    : ArrowButton(text: 'Continue', onTap: _continue),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}