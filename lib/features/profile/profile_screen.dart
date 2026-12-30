import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../auth/lets_you_in_screen.dart';
import 'edit_profile_screen.dart';
import 'invite_friends_screen.dart';
import 'language_screen.dart';
import 'notification_settings_screen.dart';
import 'payment_options_screen.dart';
import 'security_screen.dart';
import 'terms_screen.dart';

const kBlue = Color(0xFF0961F6);
const kBg = Color(0xFFF6F9FF);
const kNavy = Color(0xFF202244);
const kTeal = Color(0xFF167F71);

DocumentReference<Map<String, dynamic>> userDoc() => FirebaseFirestore.instance
    .collection('users')
    .doc(FirebaseAuth.instance.currentUser!.uid);

/// Gallery se photo pick karke Storage mein upload karta hai.
Future<void> changeAvatar(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 600, imageQuality: 80);
    if (file == null) return;
    final ref = FirebaseStorage.instance
        .ref('avatars/${FirebaseAuth.instance.currentUser!.uid}.jpg');
    await ref.putData(
        await file.readAsBytes(), SettableMetadata(contentType: 'image/jpeg'));
    await userDoc().set(
        {'avatarUrl': await ref.getDownloadURL()}, SetOptions(merge: true));
    messenger.showSnackBar(const SnackBar(content: Text('Photo updated')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Photo upload failed: $e')));
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, this.url});
  final String? url;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = url != null && url!.isNotEmpty;
    return GestureDetector(
      onTap: () => changeAvatar(context),
      child: Stack(children: [
        CircleAvatar(
          radius: 58,
          backgroundColor: kTeal,
          child: CircleAvatar(
            radius: 54,
            backgroundColor: const Color(0xFFD8D8D8),
            backgroundImage: hasPhoto ? NetworkImage(url!) : null,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: kTeal, width: 2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.image_outlined, size: 20, color: kTeal),
          ),
        ),
      ]),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.bottomNav});

  /// Apna AppBottomNav yahan pass karein.
  final Widget? bottomNav;

  void _soon(BuildContext context) => ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('Coming soon')));

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    await FirebaseAuth.instance.signOut();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LetsYouInScreen()),
          (route) => false,
    );
  }

  Widget _tile(IconData icon, String title, VoidCallback onTap,
      {String? trailing}) =>
      ListTile(
        leading: Icon(icon, color: kNavy),
        title: Text(title,
            style:
            const TextStyle(color: kNavy, fontWeight: FontWeight.w700)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (trailing != null)
            Text(trailing,
                style: const TextStyle(
                    color: kBlue, fontWeight: FontWeight.w700)),
          const Icon(Icons.chevron_right, color: kNavy),
        ]),
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
          backgroundColor: kBg,
          title: const Text('Profile',
              style: TextStyle(color: kNavy, fontWeight: FontWeight.w600))),
      bottomNavigationBar: bottomNav,
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDoc().snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Profile load nahi hui'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data!.data() ?? {};
          return ListView(padding: const EdgeInsets.all(20), children: [
            Center(child: Avatar(url: data['avatarUrl'] as String?)),
            const SizedBox(height: 12),
            Text(data['fullName'] ?? user.displayName ?? 'Student',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: kNavy)),
            Text(user.email ?? '', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            _tile(Icons.person_outline, 'Edit Profile',
                    () => _open(context, const EditProfileScreen())),
            _tile(Icons.account_balance_wallet_outlined, 'Payment Option',
                    () => _open(context, const PaymentOptionsScreen())),
            _tile(Icons.notifications_none, 'Notifications',
                    () => _open(context, const NotificationSettingsScreen())),
            _tile(Icons.verified_user_outlined, 'Security',
                    () => _open(context, const SecurityScreen())),
            _tile(Icons.translate, 'Language',
                    () => _open(context, const LanguageScreen()),
                trailing: data['language'] ?? 'English (US)'),
            _tile(Icons.visibility_outlined, 'Dark Mode', () => _soon(context)),
            _tile(Icons.shield_outlined, 'Terms & Conditions',
                    () => _open(context, const TermsScreen())),
            _tile(Icons.help_outline, 'Help Center', () => _soon(context)),
            _tile(Icons.mail_outline, 'Invite Friends',
                    () => _open(context, const InviteFriendsScreen())),
            _tile(Icons.logout, 'Logout', () => _logout(context)),
          ]);
        },
      ),
    );
  }
}