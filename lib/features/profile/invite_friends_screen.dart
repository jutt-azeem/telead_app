import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:share_plus/share_plus.dart';

import 'profile_screen.dart';

class InviteFriendsScreen extends StatefulWidget {
  const InviteFriendsScreen({super.key});

  @override
  State<InviteFriendsScreen> createState() => _InviteFriendsScreenState();
}

class _InviteFriendsScreenState extends State<InviteFriendsScreen> {
  late final Future<List<Contact>> _contacts = _load();

  Future<List<Contact>> _load() async {
    if (!await FlutterContacts.requestPermission(readonly: true)) {
      throw 'Contacts ki permission nahi mili';
    }
    final all = await FlutterContacts.getContacts(withProperties: true);
    return all.where((c) => c.phones.isNotEmpty).toList();
  }

  void _invite([String? name]) => SharePlus.instance.share(ShareParams(
      text: '${name == null ? 'Hi' : 'Hi $name'}, '
          'Telead app par mere saath seekhein!'));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar:
      AppBar(backgroundColor: kBg, title: const Text('Invite Friends')),
      body: FutureBuilder<List<Contact>>(
        future: _contacts,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(
                child: Text('Contacts load nahi huye. Neeche se share karein.'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Koi contact nahi mila'));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final c = list[i];
              return ListTile(
                tileColor: Colors.white,
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(c.displayName,
                    style: const TextStyle(
                        color: kNavy, fontWeight: FontWeight.w600)),
                subtitle: Text(c.phones.first.number),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kBlue),
                  onPressed: () => _invite(c.displayName),
                  child: const Text('Invite'),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: kBlue,
                minimumSize: const Size.fromHeight(56)),
            onPressed: () => _invite(),
            icon: const Icon(Icons.share),
            label: const Text('Share Invite Via'),
          ),
        ),
      ),
    );
  }
}