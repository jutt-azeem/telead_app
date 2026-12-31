import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../data/ai_service.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  String chatId(String name) =>
      '${uid}_${name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-')}';

  Stream<QuerySnapshot<Map<String, dynamic>>> messages(String name) => _db
      .collection('chats')
      .doc(chatId(name))
      .collection('messages')
      .orderBy('createdAt', descending: true)
      .snapshots();

  Future<void> send(String name, String text, {required bool isAi}) async {
    final chat = _db.collection('chats').doc(chatId(name));
    final msg = chat.collection('messages').doc();
    final batch = _db.batch();
    batch.set(chat, {
      'chatId': chat.id,
      'participants': [uid],
      'isAiTutor': isAi,
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    batch.set(msg, {
      'msgId': msg.id,
      'senderId': uid,
      'text': text,
      'attachmentUrl': '',
      'messageType': 'text',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    if (isAi) await _aiReply(chat, text);
  }

  Future<void> _aiReply(
      DocumentReference<Map<String, dynamic>> chat, String question) async {
    var reply = 'AI Tutor abhi available nahi hai. Thori der baad try karein.';
    try {
      if (AiService.baseUrl.isNotEmpty) {
        final token = await FirebaseAuth.instance.currentUser?.getIdToken();
        final res = await http
            .post(
          Uri.parse('${AiService.baseUrl}/api/v1/ai/tutor-chat'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'user_id': uid,
            'course_id': '',
            'message': question,
            'chat_history': [],
          }),
        )
            .timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          reply = jsonDecode(utf8.decode(res.bodyBytes))['reply'] as String;
        }
      }
    } catch (_) {/* fallback jawab */}
    final msg = chat.collection('messages').doc();
    await msg.set({
      'msgId': msg.id,
      'senderId': 'ai-tutor',
      'text': reply,
      'attachmentUrl': '',
      'messageType': 'text',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}