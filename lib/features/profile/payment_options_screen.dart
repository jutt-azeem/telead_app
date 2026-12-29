import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'add_card_screen.dart';
import 'profile_screen.dart';

class PaymentOptionsScreen extends StatelessWidget {
  const PaymentOptionsScreen({super.key});

  Widget _row(String title) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 14),
    child: ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      title: Text(title,
          style:
          const TextStyle(color: kNavy, fontWeight: FontWeight.w700)),
      trailing: const Text('Connected',
          style: TextStyle(color: kTeal, fontWeight: FontWeight.w700)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar:
      AppBar(backgroundColor: kBg, title: const Text('Payment Option')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: userDoc().collection('cards').snapshots(),
        builder: (context, snap) {
          return ListView(padding: const EdgeInsets.all(20), children: [
            // Simulated wallets (SRS: simulated checkout)
            _row('PayPal'),
            _row('Google Pay'),
            _row('Apple Pay'),
            if (snap.hasError) const Text('Cards load nahi huye'),
            for (final c in snap.data?.docs ?? [])
              _row('**** **** **** ${c.data()['last4']}'),
          ]);
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: kBlue,
                minimumSize: const Size.fromHeight(56)),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddCardScreen())),
            child: const Text('Add New Card'),
          ),
        ),
      ),
    );
  }
}