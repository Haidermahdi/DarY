import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/thread.dart';
import '../models/message.dart';
import '../services/firestore_service.dart';

class ChatRepo {
  final FirestoreService _firestoreService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ChatRepo(this._firestoreService);

  Future<Thread> getOrCreateThread({
    String? listingId,
    String? requestId,
    required List<String> participants,
  }) async {
    Query query = _firestore.collection('threads');

    if (listingId != null) {
      query = query.where('listingId', isEqualTo: listingId);
    } else if (requestId != null) {
      query = query.where('requestId', isEqualTo: requestId);
    }

    final snapshot = await query.get();
    
    try {
      final existingThread = snapshot.docs.firstWhere(
        (doc) {
          final data = doc.data() as Map<String, dynamic>;
          final threadParticipants = List<String>.from(data['participants'] ?? []);
          return threadParticipants.toSet() == participants.toSet();
        },
      );
      final data = existingThread.data() as Map<String, dynamic>;
      return Thread.fromJson({...data, 'id': existingThread.id});
    } catch (e) {
      // Thread not found, create new one
    }

    final threadId = _firestore.collection('threads').doc().id;
    final threadData = {
      'id': threadId,
      'listingId': listingId,
      'requestId': requestId,
      'participants': participants,
      'lastMessageAt': null,
      'unreadCount': <String, int>{},
    };
    await _firestore.collection('threads').doc(threadId).set(threadData);
    
    return Thread(
      id: threadId,
      listingId: listingId,
      requestId: requestId,
      participants: participants,
    );
  }

  Stream<List<Thread>> threadsStream(String userId) {
    return _firestore
        .collection('threads')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Thread.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Stream<List<Message>> messagesStream(String threadId) {
    return _firestore
        .collection('threads')
        .doc(threadId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Message.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Future<void> sendMessage({
    required String threadId,
    required String senderId,
    required String receiverId,
    required String body,
    List<String> attachments = const [],
  }) async {
    final messageId = _firestore.collection('threads').doc().id;
    final messageData = {
      'id': messageId,
      'threadId': threadId,
      'senderId': senderId,
      'receiverId': receiverId,
      'body': body,
      'attachments': attachments,
      'createdAt': FieldValue.serverTimestamp(),
      'readBy': <String>[],
    };

    await _firestore
        .collection('threads')
        .doc(threadId)
        .collection('messages')
        .doc(messageId)
        .set(messageData);

    await _firestore.collection('threads').doc(threadId).update({
      'lastMessageAt': FieldValue.serverTimestamp(),
      'unreadCount.$receiverId': FieldValue.increment(1),
    });
  }

  Future<void> markAsRead(String threadId, String userId) async {
    await _firestore
        .collection('threads')
        .doc(threadId)
        .update({'unreadCount.$userId': 0});
  }
}

final chatRepoProvider = Provider<ChatRepo>((ref) {
  return ChatRepo(ref.watch(firestoreServiceProvider));
});

