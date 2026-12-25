import 'package:flutter/material.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/inbox/call_list.dart';
import 'chat_messages_screen.dart';

class ChatPreview {
  final String name, message, time;
  final int unread;
  final bool isAi;
  const ChatPreview(this.name, this.message, this.time,
      {this.unread = 0, this.isAi = false});
}

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  static const bg = Color(0xFFF6F9FF);
  static const dark = Color(0xFF202244);
  static const teal = Color(0xFF167F71);
  static const blue = Color(0xFF0961F6);
  static const light = Color(0xFFE8F1FF);

  int tab = 0;

  // Abhi dummy data; Step 4 mein Firestore se aayega
  final chats = const [
    ChatPreview('Telead AI Tutor', 'Ask me anything about your course', 'Now',
        isAi: true),
    ChatPreview('Virginia M. Patterson', 'Hi, Good Evening Bro.!', '14:59',
        unread: 3),
    ChatPreview('Dominick S. Jenkins', 'I Just Finished It.!', '06:35',
        unread: 2),
    ChatPreview('Duncan E. Hoffman', 'How are you?', '08:10'),
    ChatPreview('Roy R. McCraney', 'OMG, This is Amazing..', '21:07',
        unread: 5),
    ChatPreview('Janice R. Norris', 'Wow, This is Really Epic', '09:15'),
    ChatPreview('Marilyn C. Amerson', 'Hi, Good Evening Bro.!', '14:59',
        unread: 3),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        foregroundColor: dark,
        title: const Text('Indox',
            style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(34, 12, 34, 0),
        child: Column(
          children: [
            Row(children: [
              _tabButton('Chat', 0),
              const SizedBox(width: 20),
              _tabButton('Calls', 1),
            ]),
            const SizedBox(height: 20),
            Expanded(
              child: tab == 0
                  ? Material(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: ListView.separated(
                  itemCount: chats.length,
                  separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: light),
                  itemBuilder: (_, i) => _chatTile(chats[i]),
                ),
              )
                  : const CallList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    final selected = tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => tab = index),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? teal : light,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(text,
              style: TextStyle(
                  color: selected ? Colors.white : dark,
                  fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _chatTile(ChatPreview c) {
    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: CircleAvatar(
        radius: 23,
        backgroundColor: c.isAi ? blue : Colors.black,
        child: c.isAi
            ? const Icon(Icons.smart_toy, color: Colors.white)
            : null,
      ),
      title: Text(c.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: dark, fontWeight: FontWeight.w600)),
      subtitle:
      Text(c.message, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (c.unread > 0)
            CircleAvatar(
              radius: 11,
              backgroundColor: blue,
              child: Text('0${c.unread}',
                  style: const TextStyle(color: Colors.white, fontSize: 11)),
            ),
          const SizedBox(height: 4),
          Text(c.time, style: const TextStyle(fontSize: 11)),
        ],
      ),
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  ChatMessagesScreen(name: c.name, isAi: c.isAi))),
    );
  }
}