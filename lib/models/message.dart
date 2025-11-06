import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String threadId;
  final String senderId;
  final String receiverId;
  final String body;
  final List<String> attachments;
  final DateTime createdAt;
  final List<String> readBy;

  Message({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.receiverId,
    required this.body,
    this.attachments = const [],
    required this.createdAt,
    this.readBy = const [],
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      threadId: json['threadId'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      body: json['body'] as String,
      attachments: List<String>.from(json['attachments'] as List? ?? []),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      readBy: List<String>.from(json['readBy'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'threadId': threadId,
      'senderId': senderId,
      'receiverId': receiverId,
      'body': body,
      'attachments': attachments,
      'createdAt': Timestamp.fromDate(createdAt),
      'readBy': readBy,
    };
  }

  Message copyWith({
    String? id,
    String? threadId,
    String? senderId,
    String? receiverId,
    String? body,
    List<String>? attachments,
    DateTime? createdAt,
    List<String>? readBy,
  }) {
    return Message(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      body: body ?? this.body,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      readBy: readBy ?? this.readBy,
    );
  }

  bool isReadBy(String userId) {
    return readBy.contains(userId);
  }
}

