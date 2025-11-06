import 'package:cloud_firestore/cloud_firestore.dart';

/// 💬 Message Model
/// Represents a single chat message

class ChatMessage {
  final String id;
  final String from; // sender uid
  final String text;
  final DateTime timestamp;
  final List<String> seenBy; // uids who have seen this message

  ChatMessage({
    required this.id,
    required this.from,
    required this.text,
    required this.timestamp,
    this.seenBy = const [],
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return ChatMessage(
      id: doc.id,
      from: data['from'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['ts'] as Timestamp?)?.toDate() ?? DateTime.now(),
      seenBy: List<String>.from(data['seen_by'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'from': from,
      'text': text,
      'ts': Timestamp.fromDate(timestamp),
      'seen_by': seenBy,
    };
  }

  /// Check if message was sent by current user
  bool isSentByMe(String currentUid) => from == currentUid;

  /// Check if message has been seen by user
  bool hasBeenSeenBy(String uid) => seenBy.contains(uid);
}

