import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  Future<void> send(String name, String text, {required bool isAi}) {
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
    return batch.commit();
  }
}