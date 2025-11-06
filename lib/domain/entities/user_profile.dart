import 'package:equatable/equatable.dart';

/// 👤 User Profile Entity
/// Domain layer entity for user profiles

class UserProfile extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String? phone;
  final String? photoURL;
  final List<String> favorites;
  final String role; // 'user' | 'agent' | 'admin'
  final String plan; // 'free' | 'pro' | 'agency'
  final int activeListingsCount;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.phone,
    this.photoURL,
    this.favorites = const [],
    this.role = 'user',
    this.plan = 'free',
    this.activeListingsCount = 0,
    required this.createdAt,
    this.lastLoginAt,
  });
  
  // Create from Firestore map
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String,
      email: map['email'] as String,
      displayName: map['displayName'] as String? ?? 'مستخدم',
      phone: map['phone'] as String?,
      photoURL: map['photoURL'] as String?,
      favorites: map['favorites'] != null
          ? List<String>.from(map['favorites'] as List)
          : [],
      role: map['role'] as String? ?? 'user',
      plan: map['plan_id'] as String? ?? 'free',
      activeListingsCount: map['active_listings_count'] as int? ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'] as String)
          : null,
    );
  }
  
  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phone': phone,
      'photoURL': photoURL,
      'favorites': favorites,
      'role': role,
      'plan_id': plan,
      'active_listings_count': activeListingsCount,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }
  
  // Copy with modifications
  UserProfile copyWith({
    String? displayName,
    String? phone,
    String? photoURL,
    List<String>? favorites,
    String? role,
    String? plan,
    int? activeListingsCount,
    DateTime? lastLoginAt,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      photoURL: photoURL ?? this.photoURL,
      favorites: favorites ?? this.favorites,
      role: role ?? this.role,
      plan: plan ?? this.plan,
      activeListingsCount: activeListingsCount ?? this.activeListingsCount,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
  
  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        phone,
        photoURL,
        favorites,
        role,
        plan,
        activeListingsCount,
        createdAt,
        lastLoginAt,
      ];
}

