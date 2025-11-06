import 'package:firebase_auth/firebase_auth.dart';

/// 🧪 Demo User for Development
/// Provides a fallback user when Firebase Auth is not available

class DemoUser {
  static const String uid = 'demo_user_001';
  static const String email = 'user@dary.app';
  static const String displayName = 'مستخدم تجريبي';
  static const String photoURL = 'https://i.pravatar.cc/300?img=12';
  static const String phone = '+9647801234567';

  /// Get current user with demo fallback
  static User? getCurrentUser() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    
    // If Firebase user exists, use it
    if (firebaseUser != null) {
      return firebaseUser;
    }
    
    // Otherwise, return null and let the app handle demo mode
    return null;
  }

  /// Check if we should use demo mode
  static bool isDemoMode() {
    return FirebaseAuth.instance.currentUser == null;
  }

  /// Get user ID (Firebase or Demo)
  static String getUserId() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    return firebaseUser?.uid ?? uid;
  }

  /// Get user email (Firebase or Demo)
  static String getUserEmail() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    return firebaseUser?.email ?? email;
  }

  /// Get user display name (Firebase or Demo)
  static String getUserDisplayName() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    return firebaseUser?.displayName ?? displayName;
  }

  /// Get user photo URL (Firebase or Demo)
  static String? getUserPhotoURL() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    return firebaseUser?.photoURL ?? photoURL;
  }

  /// Get user phone (Firebase or Demo)
  static String getUserPhone() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    return firebaseUser?.phoneNumber ?? phone;
  }
}

