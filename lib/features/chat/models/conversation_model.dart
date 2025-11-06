import 'package:cloud_firestore/cloud_firestore.dart';

/// 💬 Conversation Model
/// Represents a chat conversation between two users

class Conversation {
  final String id;
  final List<String> participants; // [buyerUid, ownerUid]
  final String propertyId;
  final String? propertyTitle;
  final String? propertyImage;
  final String? lastMessage;
  final DateTime lastTimestamp;
  final Map<String, bool> seenBy; // uid: seen

  Conversation({
    required this.id,
    required this.participants,
    required this.propertyId,
    this.propertyTitle,
    this.propertyImage,
    this.lastMessage,
    required this.lastTimestamp,
    this.seenBy = const {},
  });

  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Conversation(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      propertyId: data['property_id'] ?? '',
      propertyTitle: data['property_title'],
      propertyImage: data['property_image'],
      lastMessage: data['last_message'],
      lastTimestamp: (data['last_ts'] as Timestamp?)?.toDate() ?? DateTime.now(),
      seenBy: Map<String, bool>.from(data['seen_by'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'participants': participants,
      'property_id': propertyId,
      'property_title': propertyTitle,
      'property_image': propertyImage,
      'last_message': lastMessage,
      'last_ts': Timestamp.fromDate(lastTimestamp),
      'seen_by': seenBy,
    };
  }

  /// Get the other participant's uid
  String getOtherParticipant(String currentUid) {
    return participants.firstWhere(
      (uid) => uid != currentUid,
      orElse: () => participants.first,
    );
  }

  /// Check if current user has seen latest message
  bool hasSeenMessage(String currentUid) {
    return seenBy[currentUid] == true;
  }
}

