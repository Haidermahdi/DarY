import 'package:cloud_firestore/cloud_firestore.dart';

class Thread {
  final String id;
  final String? listingId;
  final String? requestId;
  final List<String> participants;
  final DateTime? lastMessageAt;
  final Map<String, int> unreadCount;

  Thread({
    required this.id,
    this.listingId,
    this.requestId,
    required this.participants,
    this.lastMessageAt,
    this.unreadCount = const {},
  });

  factory Thread.fromJson(Map<String, dynamic> json) {
    return Thread(
      id: json['id'] as String,
      listingId: json['listingId'] as String?,
      requestId: json['requestId'] as String?,
      participants: List<String>.from(json['participants'] as List),
      lastMessageAt: json['lastMessageAt'] != null
          ? (json['lastMessageAt'] as Timestamp).toDate()
          : null,
      unreadCount: Map<String, int>.from(
          json['unreadCount'] as Map? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'listingId': listingId,
      'requestId': requestId,
      'participants': participants,
      'lastMessageAt': lastMessageAt != null
          ? Timestamp.fromDate(lastMessageAt!)
          : null,
      'unreadCount': unreadCount,
    };
  }

  Thread copyWith({
    String? id,
    String? listingId,
    String? requestId,
    List<String>? participants,
    DateTime? lastMessageAt,
    Map<String, int>? unreadCount,
  }) {
    return Thread(
      id: id ?? this.id,
      listingId: listingId ?? this.listingId,
      requestId: requestId ?? this.requestId,
      participants: participants ?? this.participants,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

