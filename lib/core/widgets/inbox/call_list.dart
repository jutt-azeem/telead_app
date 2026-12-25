import 'package:flutter/material.dart';
import '../../screens/voice_call_screen.dart';

class CallList extends StatelessWidget {
  const CallList({super.key});

  static const calls = [
    ('Patricia D. Regalado', 'Incoming', 'Nov 03'),
    ('Jonathon K. Nix', 'Incoming', 'Nov 05'),
    ('Ellen N. Cranford', 'Outgoing', 'Nov 06'),
    ('William W. Spicer', 'Missed', 'Nov 15'),
    ('Scott D. Chambers', 'Outgoing', 'Nov 17'),
    ('Hilda M. Hernandez', 'Missed', 'Nov 18'),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        itemCount: calls.length,
        separatorBuilder: (_, __) =>
        const Divider(height: 1, color: Color(0xFFE8F1FF)),
        itemBuilder: (context, i) {
          final (name, type, date) = calls[i];
          final (icon, color) = switch (type) {
            'Incoming' => (Icons.add_box_outlined, const Color(0xFF3B2F9E)),
            'Outgoing' => (
            Icons.indeterminate_check_box_outlined,
            const Color(0xFF167F71)
            ),
            _ => (Icons.disabled_by_default_outlined, Colors.red),
          };
          return ListTile(
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            leading: const CircleAvatar(
                radius: 23, backgroundColor: Colors.black),
            title: Text(name,
                style: const TextStyle(
                    color: Color(0xFF202244), fontWeight: FontWeight.w600)),
            subtitle: Row(children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Flexible(child: Text('$type  |  $date, 2026')),
            ]),
            trailing: IconButton(
              icon: const Icon(Icons.phone_in_talk_outlined,
                  color: Color(0xFF0961F6)),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => VoiceCallScreen(name: name))),
            ),
          );
        },
      ),
    );
  }
}