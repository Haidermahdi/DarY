import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// 🔐 Auth Service
/// Handles Firebase authentication

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  /// Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  /// Initialize auth - just check if user is already logged in
  Future<void> initialize() async {
    try {
      // Check if user is already logged in
      if (_auth.currentUser != null) {
        debugPrint('✅ User already logged in: ${_auth.currentUser!.email}');
      } else {
        debugPrint('ℹ️ No user logged in');
      }
    } catch (e) {
      debugPrint('❌ Auth initialization error: $e');
    }
  }

  /// Login with email/password
  /// Note: User document loading is handled by AuthRepo._loadUser
  Future<User?> loginWithEmailPassword(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Don't create user document here - AuthRepo will handle it
      return credential.user;
    } catch (e) {
      debugPrint('❌ Login error: $e');
      rethrow;
    }
  }

  /// Login with email (alias for compatibility)
  Future<UserCredential> loginWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Register with email
  /// Note: User document creation is handled by AuthRepo._ensureUserProfile
  Future<UserCredential> registerWithEmail(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    // Don't create user document here - AuthRepo will handle it with proper structure
    return credential;
  }

  /// Login with phone OTP
  Future<void> loginWithPhoneOtp({
    required String phoneNumber,
    required Function(String) codeSent,
    required Function(PhoneAuthCredential) verificationCompleted,
    required Function(String) verificationFailed,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: verificationCompleted,
      verificationFailed: (FirebaseAuthException e) {
        verificationFailed(e.message ?? 'Verification failed');
      },
      codeSent: (String verificationId, int? resendToken) {
        codeSent(verificationId);
      },
      codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
    );
  }

  /// Verify OTP
  Future<UserCredential> verifyOtp(String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      debugPrint('❌ Error getting user data: $e');
      return null;
    }
  }

  /// Update user data
  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(uid).update(data);
      debugPrint('✅ User data updated in Firestore');
    } catch (e) {
      debugPrint('⚠️ Error updating user data (Firestore may not be available): $e');
      // Don't rethrow - allow demo mode to work without Firestore
    }
  }
}
