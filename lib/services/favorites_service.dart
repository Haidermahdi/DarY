import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// ❤️ Favorites Service
/// Unified favorites management with Firestore

class FavoritesService {
  final FirebaseFirestore _firestore;

  FavoritesService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get user's favorites list
  Future<List<String>> getUserFavorites(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data();
      if (data == null) return [];
      
      final favorites = data['favorites'];
      if (favorites is List) {
        return List<String>.from(favorites);
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error getting favorites: $e');
      return [];
    }
  }

  /// Stream of user's favorites
  Stream<List<String>> watchUserFavorites(String uid) {
    try {
      return _firestore
          .collection('users')
          .doc(uid)
          .snapshots()
          .map((doc) {
        final data = doc.data();
        if (data == null) return <String>[];
        
        final favorites = data['favorites'];
        if (favorites is List) {
          return List<String>.from(favorites);
        }
        return <String>[];
      }).handleError((e) {
        debugPrint('⚠️ Stream error (demo mode): $e');
        return <String>[];
      });
    } catch (e) {
      debugPrint('⚠️ Stream creation failed (demo mode): $e');
      return Stream.value(<String>[]);
    }
  }

  /// Check if property is in favorites
  Future<bool> isFavorite(String uid, String propertyId) async {
    final favorites = await getUserFavorites(uid);
    return favorites.contains(propertyId);
  }

  /// Add property to favorites
  Future<void> addToFavorites(String uid, String propertyId) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'favorites': FieldValue.arrayUnion([propertyId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('✅ Added to favorites: $propertyId');
    } catch (e) {
      debugPrint('❌ Error adding to favorites: $e');
      // If user document doesn't exist, create it with favorites
      try {
        await _firestore.collection('users').doc(uid).set({
          'favorites': [propertyId],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        debugPrint('✅ Created user document and added to favorites');
      } catch (e2) {
        debugPrint('❌ Failed to create user document: $e2');
        rethrow;
      }
    }
  }

  /// Remove property from favorites
  Future<void> removeFromFavorites(String uid, String propertyId) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'favorites': FieldValue.arrayRemove([propertyId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('✅ Removed from favorites: $propertyId');
    } catch (e) {
      debugPrint('❌ Error removing from favorites: $e');
      rethrow;
    }
  }

  /// Toggle favorite status
  Future<bool> toggleFavorite(String uid, String propertyId) async {
    final isFav = await isFavorite(uid, propertyId);
    if (isFav) {
      await removeFromFavorites(uid, propertyId);
      return false;
    } else {
      await addToFavorites(uid, propertyId);
      return true;
    }
  }

  /// Clear all favorites
  Future<void> clearAllFavorites(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'favorites': [],
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('✅ Cleared all favorites');
    } catch (e) {
      debugPrint('❌ Error clearing favorites: $e');
      rethrow;
    }
  }

  /// Initialize default favorites for demo user (first time only)
  Future<void> initializeDefaultFavorites(String uid) async {
    try {
      final favorites = await getUserFavorites(uid);
      if (favorites.isEmpty) {
        // Add first 3 properties as default favorites (if they exist in JSON)
        // IDs should match actual property IDs from advanced_properties.json
        final defaultFavorites = <String>[];
        for (final propId in defaultFavorites) {
          await addToFavorites(uid, propId);
        }
        debugPrint('✅ Initialized default favorites');
      }
    } catch (e) {
      debugPrint('⚠️ Error initializing default favorites: $e');
    }
  }
}

