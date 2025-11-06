import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart' as app_user;
import '../services/auth_service.dart';
import '../services/firestore_service.dart' show FirestoreService, firestoreServiceProvider;

class AuthRepo extends StateNotifier<app_user.User?> {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthRepo(this._authService, this._firestoreService) : super(null) {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null) {
        await _loadUser(firebaseUser.uid);
      } else {
        state = null;
      }
    });
  }

  Future<void> _loadUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        state = app_user.User.fromJson({...doc.data()!, 'id': doc.id});
        debugPrint('✅ User profile loaded: $userId');
      } else {
        debugPrint('⚠️ User document not found: $userId');
        state = null;
      }
    } catch (e) {
      debugPrint('❌ Error loading user: $e');
      state = null;
      rethrow;
    }
  }

  Stream<app_user.User?> currentUserStream() {
    return _authService.authStateChanges.asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists) {
        return app_user.User.fromJson({...doc.data()!, 'id': doc.id});
      }
      return null;
    });
  }

  Future<UserCredential> loginWithEmail(String email, String password) async {
    final credential = await _authService.loginWithEmail(email, password);
    await _ensureUserProfile(credential.user!);
    return credential;
  }

  Future<UserCredential> registerWithEmail(
      String email, String password, {String? name, String? phone}) async {
    final credential = await _authService.registerWithEmail(email, password);
    if (credential.user != null) {
      await _ensureUserProfile(credential.user!, name: name, phone: phone);
    }
    return credential;
  }

  Future<void> loginWithPhoneOtp({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(PhoneAuthCredential credential) verificationCompleted,
    required Function(String error) verificationFailed,
    required Function(String verificationId) codeAutoRetrievalTimeout,
  }) async {
    await _authService.loginWithPhoneOtp(
      phoneNumber: phoneNumber,
      codeSent: codeSent,
      verificationCompleted: (credential) async {
        final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
        if (userCredential.user != null) {
          await _ensureUserProfile(userCredential.user!, phone: phoneNumber);
          verificationCompleted(credential);
        }
      },
      verificationFailed: verificationFailed,
      codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
    );
  }

  Future<UserCredential> verifyOtp(String verificationId, String smsCode, {String? phoneNumber}) async {
    final credential = await _authService.verifyOtp(verificationId, smsCode);
    if (credential.user != null) {
      await _ensureUserProfile(credential.user!, phone: phoneNumber);
    }
    return credential;
  }

  Future<void> _ensureUserProfile(firebase_auth.User firebaseUser, {String? name, String? phone, String? email}) async {
    try {
      final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (!userDoc.exists) {
        final user = app_user.User(
          id: firebaseUser.uid,
          role: app_user.UserRole.seeker,
          name: name ?? firebaseUser.displayName ?? 'مستخدم',
          phone: phone ?? firebaseUser.phoneNumber ?? '',
          email: email ?? firebaseUser.email,
          createdAt: DateTime.now(),
        );
        final userData = user.toJson();
        // Remove 'id' from data since it's the document ID
        userData.remove('id');
        await _firestore.collection('users').doc(firebaseUser.uid).set(userData);
        state = user;
      } else {
        await _loadUser(firebaseUser.uid);
      }
    } catch (e) {
      debugPrint('❌ Error in _ensureUserProfile: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = null;
  }

  Future<void> createUserProfile(app_user.User user) async {
    await _firestore.collection('users').doc(user.id).set(user.toJson());
    state = user;
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    final userId = _authService.currentUserId;
    if (userId != null) {
      await _firestore.collection('users').doc(userId).update(data);
      await _loadUser(userId);
    }
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService(
  auth: FirebaseAuth.instance,
  firestore: FirebaseFirestore.instance,
));
final authRepoProvider =
    StateNotifierProvider<AuthRepo, app_user.User?>((ref) {
  return AuthRepo(
    ref.watch(authServiceProvider),
    ref.watch(firestoreServiceProvider),
  );
});

