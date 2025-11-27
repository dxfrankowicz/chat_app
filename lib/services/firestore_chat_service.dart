import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/models/chat.dart';
import 'package:chat_app/models/message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chat_app/di/di_config.dart';
import '../models/app_user.dart';

class FirestoreChatService {
  final _firestoreChats = FirebaseFirestore.instance.collection('chats').withConverter(
      fromFirestore: (DocumentSnapshot<Map<String, dynamic>> snapshot, SnapshotOptions? snapshotOptions) {
        final json = snapshot.data()!;
        return Chat.fromJson(json);
      },
      toFirestore: (Chat c, _) => c.toJson());

  Stream<List<Chat>> getChats() {
    final userId = getIt<AppUserRepository>().user!.uid;

    return _firestoreChats
        .where('participantsIds', arrayContains: userId)
        .snapshots()
        .asyncMap((snapshot) => snapshot.docs.map((d) => d.data()).toList());
  }

  Stream<DocumentSnapshot<Chat>> getChatById(String uid) {
    return _firestoreChats.doc(uid).snapshots();
  }

  Stream<List<Message>> messagesStream(String chatId) {
    return _firestoreChats
        .doc(chatId)
        .collection('messages')
        .orderBy('time', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Message.fromJson(doc.data())).toList());
  }

  Future<Chat> _createChat(List<AppUser> users) async {
    users.add(getIt<AppUserRepository>().user!);
    final participantsMap = {for (final u in users) u.uid: u};

    final ids = users.map((e) => e.uid).toList();
    final uid = FirebaseFirestore.instance.collection('chats').doc().id;

    final chat = Chat(
      participantsMap,
      null,
      ids,
      uid,
    );

    Map<String, dynamic> json = chat.toJson();
    json['participants'] = {for (final u in users) u.uid: u.toJson()};

    await FirebaseFirestore.instance.collection('chats').doc(uid).set(json);
    return chat;
  }

  Future<Chat?> _findChatWithUser(String otherUserId) async {
    final currentUserId = getIt<AppUserRepository>().user!.uid;
    final snap = await _firestoreChats.where('participantsIds', arrayContains: currentUserId).get();

    for (var doc in snap.docs) {
      final data = doc.data();
      final List participants = data.participantsIds;
      if (participants.contains(otherUserId)) {
        return data;
      }
    }
    return null;
  }

  Future<Chat> findOrCreateChat(AppUser otherUser) async {
    final chat = await _findChatWithUser(otherUser.uid);
    if (chat != null) {
      return chat;
    } else {
      return await _createChat([otherUser]);
    }
  }

  Future<void> sendMessage({required String chatUid, required Message message}) async {
    final messagesRef = _firestoreChats.doc(chatUid).collection('messages');

    final chatRef = FirebaseFirestore.instance.collection('chats').doc(chatUid);

    final batch = FirebaseFirestore.instance.batch();

    final msgRef = messagesRef.doc();
    batch.set(msgRef, message.toJson());

    batch.update(chatRef, {
      'lastMessage': message.toJson(),
    });

    return await batch.commit();
  }
}
