import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// 👥 Test Accounts Creation Service
/// Creates test accounts for admin, agent, and user roles

class TestAccountsService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create all test accounts
  Future<void> createTestAccounts() async {
    try {
      debugPrint('🔄 Creating test accounts...');

      // Admin account
      await _createAccount(
        email: 'admin@dary.app',
        password: '123456',
        displayName: 'مدير النظام',
        role: 'admin',
        phone: '+9647800000001',
      );

      // Agent account
      await _createAccount(
        email: 'agent@dary.app',
        password: '123456',
        displayName: 'وسيط عقاري',
        role: 'agent',
        phone: '+9647800000002',
      );

      // User account
      await _createAccount(
        email: 'user@dary.app',
        password: '123456',
        displayName: 'مستخدم عادي',
        role: 'user',
        phone: '+9647800000003',
      );

      debugPrint('✅ All test accounts created successfully!');
    } catch (e) {
      debugPrint('❌ Error creating test accounts: $e');
      rethrow;
    }
  }

  /// Create a single account
  Future<void> _createAccount({
    required String email,
    required String password,
    required String displayName,
    required String role,
    required String phone,
  }) async {
    try {
      // Check if user already exists
      try {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        debugPrint('⏭️ Account $email already exists, skipping...');
        await _auth.signOut();
        return;
      } catch (e) {
        // User doesn't exist, continue to create
      }

      // Create Firebase Auth user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw Exception('Failed to create user: $email');
      }

      // Update display name
      await user.updateDisplayName(displayName);

      // Create user document in Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'email': email,
        'displayName': displayName,
        'phone': phone,
        'role': role,
        'photoURL': null,
        'favorites': [],
        'plan': role == 'admin' ? 'agency' : (role == 'agent' ? 'pro' : 'free'),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ Created account: $email ($role)');

      // Sign out after creation
      await _auth.signOut();
    } catch (e) {
      debugPrint('❌ Error creating account $email: $e');
      // Don't rethrow - continue with other accounts
    }
  }

  /// Delete all test accounts (for cleanup)
  Future<void> deleteTestAccounts() async {
    try {
      debugPrint('🔄 Deleting test accounts...');

      final emails = ['admin@dary.app', 'agent@dary.app', 'user@dary.app'];

      for (final email in emails) {
        try {
          final credential = await _auth.signInWithEmailAndPassword(
            email: email,
            password: '123456',
          );

          final user = credential.user;
          if (user != null) {
            // Delete Firestore document
            await _firestore.collection('users').doc(user.uid).delete();

            // Delete Auth user
            await user.delete();

            debugPrint('✅ Deleted account: $email');
          }
        } catch (e) {
          debugPrint('⚠️ Could not delete $email: $e');
        }
      }

      debugPrint('✅ Test accounts cleanup completed');
    } catch (e) {
      debugPrint('❌ Error deleting test accounts: $e');
    }
  }
}
