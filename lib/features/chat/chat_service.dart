import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'models/conversation_model.dart';
import 'models/message_model.dart';

/// 💬 Chat Service
/// Handles all chat-related Firestore operations

class ChatService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Get or create conversation between current user and property owner
  Future<String> getOrCreateConversation({
    String? currentUserId, // Optional: will use demo user if not provided
    required String ownerId,
    required String propertyId,
    String? propertyTitle,
    String? propertyImage,
  }) async {
    // Use provided userId, or try Firebase, or fallback to demo user
    currentUserId ??= _auth.currentUser?.uid ?? 'demo-user-001';
    
    print('💬 Creating conversation: User=$currentUserId, Owner=$ownerId, Property=$propertyId');

    // Check if conversation already exists
    final existingConversation = await _firestore
        .collection('conversations')
        .where('participants', arrayContains: currentUserId)
        .where('property_id', isEqualTo: propertyId)
        .limit(1)
        .get();

    if (existingConversation.docs.isNotEmpty) {
      return existingConversation.docs.first.id;
    }

    // Create new conversation
    final conversationData = {
      'participants': [currentUserId, ownerId],
      'property_id': propertyId,
      'property_title': propertyTitle,
      'property_image': propertyImage,
      'last_message': null,
      'last_ts': FieldValue.serverTimestamp(),
      'seen_by': {currentUserId: true, ownerId: false},
    };

    final docRef = await _firestore.collection('conversations').add(conversationData);
    return docRef.id;
  }

  /// Send a message in a conversation
  Future<void> sendMessage({
    required String conversationId,
    required String text,
    String? currentUserId, // Optional: will use demo user if not provided
  }) async {
    // Use provided userId, or try Firebase, or fallback to demo user
    currentUserId ??= _auth.currentUser?.uid ?? 'demo-user-001';

    // Add message to subcollection
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .add({
      'from': currentUserId,
      'text': text,
      'ts': FieldValue.serverTimestamp(),
      'seen_by': [currentUserId],
    });

    // Update conversation last message
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .update({
      'last_message': text,
      'last_ts': FieldValue.serverTimestamp(),
      'seen_by': {currentUserId: true}, // Reset seen status
    });
  }

  /// Get conversations for current user
  Stream<List<Conversation>> getMyConversations({String? currentUserId}) {
    // Use provided userId, or try Firebase, or fallback to demo user
    currentUserId ??= _auth.currentUser?.uid ?? 'demo-user-001';

    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: currentUserId)
        .orderBy('last_ts', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Conversation.fromFirestore(doc))
            .toList());
  }

  /// Get messages in a conversation
  Stream<List<ChatMessage>> getMessages(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('ts', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromFirestore(doc))
            .toList());
  }

  /// Mark conversation as seen
  Future<void> markAsSeen(String conversationId, {String? currentUserId}) async {
    // Use provided userId, or try Firebase, or fallback to demo user
    currentUserId ??= _auth.currentUser?.uid ?? 'demo-user-001';

    try {
      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .update({
        'seen_by.$currentUserId': true,
      });
    } catch (e) {
      debugPrint('⚠️ Error marking as seen (Firestore may not be available): $e');
      // Continue anyway - this is not critical
    }
  }
}

