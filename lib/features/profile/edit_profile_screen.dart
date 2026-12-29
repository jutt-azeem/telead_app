import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'profile_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController();
  final _nick = TextEditingController();
  final _phone = TextEditingController();
  final _occupation = TextEditingController();
  final _email = TextEditingController(
      text: FirebaseAuth.instance.currentUser?.email ?? '');
  DateTime? _dob;
  String? _gender;
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = (await userDoc().get()).data() ?? {};
      if (!mounted) return;
      setState(() {
        _name.text = data['fullName'] ?? '';
        _nick.text = data['nickname'] ?? '';
        _phone.text = data['phone'] ?? '';
        _occupation.text = data['occupation'] ?? '';
        _dob = (data['dob'] as Timestamp?)?.toDate();
        final g = data['gender'];
        _gender = ['Male', 'Female', 'Other'].contains(g) ? g : null;
        _loaded = true; // load fail ho to save band rehta hai
      });
    } catch (e) {
      _show('Profile load nahi hui: $e');
    }
  }

  void _show(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return _show('Full name likhein');
    setState(() => _saving = true);
    try {
      await userDoc().set({
        'fullName': _name.text.trim(),
        'nickname': _nick.text.trim(),
        'phone': _phone.text.trim(),
        'occupation': _occupation.text.trim(),
        'gender': _gender,
        'dob': _dob == null ? null : Timestamp.fromDate(_dob!),
      }, SetOptions(merge: true));
      _show('Profile updated');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _show('Update failed: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _dob = picked);
  }

  InputDecoration _decor(String hint, [IconData? icon]) => InputDecoration(
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none),
  );

  Widget _gap(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 14), child: child);

  Widget _field(TextEditingController c, String hint,
      {IconData? icon, TextInputType? type, bool readOnly = false}) =>
      _gap(TextField(
          controller: c,
          keyboardType: type,
          readOnly: readOnly,
          decoration: _decor(hint, icon)));

  @override
  void dispose() {
    for (final c in [_name, _nick, _phone, _occupation, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
          backgroundColor: kBg,
          title: const Text('Edit Profile',
              style: TextStyle(color: kNavy, fontWeight: FontWeight.w600))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: userDoc().snapshots(),
            builder: (_, s) =>
                Avatar(url: s.data?.data()?['avatarUrl'] as String?),
          ),
        ),
        const SizedBox(height: 24),
        _field(_name, 'Full Name'),
        _field(_nick, 'Nick Name'),
        _gap(InkWell(
          onTap: _pickDob,
          child: InputDecorator(
            decoration: _decor('', Icons.calendar_month_outlined),
            child: Text(_dob == null
                ? 'Date of Birth'
                : '${_dob!.day}/${_dob!.month}/${_dob!.year}'),
          ),
        )),
        _field(_email, 'Email', icon: Icons.mail_outline, readOnly: true),
        _field(_phone, 'Phone (+92 ...)',
            icon: Icons.phone_outlined, type: TextInputType.phone),
        _gap(InputDecorator(
          decoration: _decor(''),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _gender,
              isDense: true,
              isExpanded: true,
              hint: const Text('Gender'),
              items: ['Male', 'Female', 'Other']
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (g) => setState(() => _gender = g),
            ),
          ),
        )),
        _field(_occupation, 'Student'),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: kBlue, minimumSize: const Size.fromHeight(56)),
          onPressed: _loaded && !_saving ? _save : null,
          child: Text(_saving ? 'Updating...' : 'Update'),
        ),
      ]),
    );
  }
}