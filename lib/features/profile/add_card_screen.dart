import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'profile_screen.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _number, _expiry, _cvv]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _checkExpiry(String? v) {
    final m = RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$').firstMatch(v ?? '');
    if (m == null) return 'MM/YY';
    final end =
    DateTime(2000 + int.parse(m[2]!), int.parse(m[1]!) + 1);
    return end.isAfter(DateTime.now()) ? null : 'Expired';
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      // Sirf last 4 digits save hote hain. Full number aur CVV kabhi nahi.
      await userDoc().collection('cards').add({
        'holderName': _name.text.trim(),
        'last4': _number.text.substring(12),
        'expiry': _expiry.text,
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Card save nahi hua: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(String label, TextEditingController c,
      FormFieldValidator<String> validator,
      {int? digits, bool hide = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          validator: validator,
          obscureText: hide,
          onChanged: (_) => setState(() {}),
          keyboardType: digits == null ? null : TextInputType.number,
          inputFormatters: digits == null
              ? null
              : [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(digits),
          ],
          decoration: InputDecoration(
              labelText: label, filled: true, fillColor: Colors.white),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white, fontSize: 18);
    return Scaffold(
      backgroundColor: kBg,
      appBar:
      AppBar(backgroundColor: kBg, title: const Text('Add New Card')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
                color: kBlue, borderRadius: BorderRadius.circular(20)),
            child:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.credit_card, color: Colors.white),
              const SizedBox(height: 24),
              Text(
                  _number.text.isEmpty
                      ? '**** **** **** ****'
                      : _number.text,
                  style: white),
              Text('VALID THRU ${_expiry.text}', style: white),
              Text(_name.text.toUpperCase(), style: white),
            ]),
          ),
          _field('Card Name*', _name,
                  (v) => (v ?? '').trim().isEmpty ? 'Naam likhein' : null),
          _field('Card Number*', _number,
                  (v) => v?.length == 16 ? null : '16 digits likhein',
              digits: 16),
          _field('Expiry Date* (MM/YY)', _expiry, _checkExpiry),
          _field('CVV*', _cvv, (v) => v?.length == 3 ? null : '3 digits',
              digits: 3, hide: true),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: kBlue,
                minimumSize: const Size.fromHeight(56)),
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Saving...' : 'Add New Card'),
          ),
        ]),
      ),
    );
  }
}