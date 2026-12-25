import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import 'voice_call_screen.dart';

class Message {
  final String text, time;
  final bool isMine;
  const Message(this.text, this.time, {this.isMine = false});
}

class ChatMessagesScreen extends StatefulWidget {
  final String name;
  final bool isAi;
  const ChatMessagesScreen({super.key, required this.name, this.isAi = false});

  @override
  State<ChatMessagesScreen> createState() => _ChatMessagesScreenState();
}

class _ChatMessagesScreenState extends State<ChatMessagesScreen> {
  static const bg = Color(0xFFF6F9FF);
  static const dark = Color(0xFF202244);
  static const green = Color(0xFF4D935F);
  static const blue = Color(0xFF0961F6);
  static const light = Color(0xFFE8F1FF);

  final controller = TextEditingController();
  final service = ChatService();
  late final stream = service.messages(widget.name);

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    controller.clear();
    setState(() {});
    service
        .send(widget.name, text, isAi: widget.isAi)
        .catchError((e) => _later('Send nahi hua: $e'));
  }

  void _later(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _call() {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => VoiceCallScreen(name: widget.name)));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        foregroundColor: dark,
        title: Text(widget.isAi ? widget.name : 'Indox',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          if (!widget.isAi)
            IconButton(
                icon: const Icon(Icons.call_outlined), onPressed: _call),
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 26, vertical: 6),
              decoration: BoxDecoration(
                color: light,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Today',
                  style: TextStyle(color: dark, fontWeight: FontWeight.w700)),
            ),
            Expanded(child: _messageList()),
            _inputBar(),
          ],
        ),
      ),
    );
  }

  Widget _messageList() {
    return StreamBuilder(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data!.docs;
        if (docs.isEmpty) {
          return Center(
              child: Text(widget.isAi
                  ? 'Ask me anything about your course.'
                  : 'Say hello 👋'));
        }
        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.fromLTRB(34, 20, 34, 10),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final d = docs[i].data();
            final at = d['createdAt']?.toDate();
            return _bubble(Message(
              d['text'] ?? '',
              at == null
                  ? 'Now'
                  : TimeOfDay.fromDateTime(at).format(context),
              isMine: d['senderId'] == service.uid,
            ));
          },
        );
      },
    );
  }

  Widget _bubble(Message m) {
    final textColor = m.isMine ? dark : Colors.white;
    return Align(
      alignment: m.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 270),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
        decoration: BoxDecoration(
          color: m.isMine ? light : green,
          borderRadius: m.isMine
              ? const BorderRadius.horizontal(left: Radius.circular(14))
              : const BorderRadius.horizontal(right: Radius.circular(14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(m.text,
                style: TextStyle(
                    color: textColor, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(m.time, style: TextStyle(color: textColor, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _inputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(34, 8, 34, 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 6, 8, 6),
        decoration: BoxDecoration(
          border: Border.all(color: light, width: 2),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: (_) => _send(),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Message',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
            ),
          ),
          IconButton(
              icon: const Icon(Icons.attach_file),
              onPressed: () => _later('Attachment baad mein')),
          CircleAvatar(
            radius: 23,
            backgroundColor: blue,
            child: IconButton(
              icon: Icon(controller.text.isEmpty ? Icons.mic_none : Icons.send,
                  color: Colors.white),
              onPressed: _send,
            ),
          ),
        ]),
      ),
    );
  }
}