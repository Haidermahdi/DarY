import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { seeker, owner, agent }

extension UserRoleExtension on UserRole {
  String get value {
    switch (this) {
      case UserRole.seeker:
        return 'seeker';
      case UserRole.owner:
        return 'owner';
      case UserRole.agent:
        return 'agent';
    }
  }

  static UserRole fromString(String value) {
    switch (value) {
      case 'seeker':
        return UserRole.seeker;
      case 'owner':
        return UserRole.owner;
      case 'agent':
        return UserRole.agent;
      default:
        return UserRole.seeker;
    }
  }
}

class User {
  final String id;
  final UserRole role;
  final String name;
  final String phone;
  final String? email;
  final String? city;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime? lastActiveAt;

  User({
    required this.id,
    required this.role,
    required this.name,
    required this.phone,
    this.email,
    this.city,
    this.avatarUrl,
    required this.createdAt,
    this.lastActiveAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      role: UserRoleExtension.fromString(json['role'] as String? ?? 'seeker'),
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      city: json['city'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      lastActiveAt: json['lastActiveAt'] != null
          ? (json['lastActiveAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role.value,
      'name': name,
      'phone': phone,
      'email': email,
      'city': city,
      'avatarUrl': avatarUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActiveAt': lastActiveAt != null
          ? Timestamp.fromDate(lastActiveAt!)
          : null,
    };
  }

  User copyWith({
    String? id,
    UserRole? role,
    String? name,
    String? phone,
    String? email,
    String? city,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  }) {
    return User(
      id: id ?? this.id,
      role: role ?? this.role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      city: city ?? this.city,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}

