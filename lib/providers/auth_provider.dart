import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../core/di/injection.dart';

/// 🔐 Auth Provider
/// Provides current user state to all widgets

class AuthProvider extends ChangeNotifier {
  late final AuthService _authService;
  User? _currentUser;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  AuthProvider() {
    _authService = getIt<AuthService>();
    _init();
  }

  User? get currentUser => _currentUser;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null && _userData != null;

  String get userId => _currentUser?.uid ?? '';
  String get userEmail => _currentUser?.email ?? _userData?['email'] ?? '';
  String get userName => _currentUser?.displayName ?? _userData?['displayName'] ?? _userData?['name'] ?? '';
  String get userPhone => _currentUser?.phoneNumber ?? _userData?['phone'] ?? '';
  String? get userPhoto => _currentUser?.photoURL ?? _userData?['photoURL'];

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    debugPrint('🔐 Initializing Auth...');
    
    try {
      // Wait for Firebase to respond
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if we have a current user
      final currentUser = _authService.currentUser;
      
      if (currentUser != null) {
        // Firebase user found
        debugPrint('✅ Firebase user found: ${currentUser.email}');
        _currentUser = currentUser;
        try {
          _userData = await _authService.getUserData(currentUser.uid);
          debugPrint('✅ User data loaded successfully');
        } catch (e) {
          debugPrint('❌ Failed to get user data: $e');
          // Clear state if user data cannot be loaded
          _currentUser = null;
          _userData = null;
        }
      } else {
        debugPrint('ℹ️ No Firebase user found');
        _currentUser = null;
        _userData = null;
      }
      
      _isLoading = false;
      notifyListeners();
      
      // Listen to auth state changes for future updates
      _authService.authStateChanges.listen((user) async {
        _currentUser = user;
        if (user != null) {
          try {
            _userData = await _authService.getUserData(user.uid);
          } catch (e) {
            debugPrint('❌ Error loading user data: $e');
            _userData = null;
          }
        } else {
          _userData = null;
        }
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      debugPrint('❌ Firebase initialization failed: $e');
      _currentUser = null;
      _userData = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh user data
  Future<void> refreshUserData() async {
    if (_currentUser != null) {
      try {
        _userData = await _authService.getUserData(_currentUser!.uid);
        notifyListeners();
      } catch (e) {
        debugPrint('❌ Error refreshing user data: $e');
      }
    }
  }

  /// Update user data
  Future<void> updateUserData(Map<String, dynamic> data) async {
    if (_currentUser != null) {
      // Update in Firestore
      await _authService.updateUserData(_currentUser!.uid, data);
      await refreshUserData();
    }
  }

  /// Logout
  Future<void> logout() async {
    debugPrint('🔄 Logging out...');
    
    try {
      // Sign out from Firebase
      await _authService.signOut();
      debugPrint('✅ Signed out from Firebase');
    } catch (e) {
      debugPrint('❌ Error signing out from Firebase: $e');
    }
    
    // Clear local state
    _currentUser = null;
    _userData = null;
    _isLoading = false;
    
    notifyListeners();
    
    debugPrint('✅ Logout complete');
  }
}

