import 'package:flutter/foundation.dart';
import '../services/favorites_service.dart';
import '../core/di/injection.dart';

/// ❤️ Favorites Provider
/// Manages favorites state across the app

class FavoritesProvider extends ChangeNotifier {
  late final FavoritesService _favoritesService;
  final String userId;
  
  List<String> _favorites = [];
  bool _isLoading = true;

  FavoritesProvider({required this.userId}) {
    _favoritesService = FavoritesService();
    _init();
  }

  List<String> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> _init() async {
    _isLoading = true;
    notifyListeners();

    try {
      _favorites = await _favoritesService.getUserFavorites(userId);
      
      // Initialize default favorites if empty (demo mode)
      if (_favorites.isEmpty) {
        await _favoritesService.initializeDefaultFavorites(userId);
        _favorites = await _favoritesService.getUserFavorites(userId);
      }
      
      _isLoading = false;
      notifyListeners();

      // Listen to changes (only if not in demo mode)
      try {
        _favoritesService.watchUserFavorites(userId).listen((favs) {
          _favorites = favs;
          notifyListeners();
        });
      } catch (e) {
        debugPrint('⚠️ Stream subscription failed (demo mode): $e');
      }
    } catch (e) {
      debugPrint('❌ Error initializing favorites, using demo mode: $e');
      // Fallback: Use default in-memory favorites for demo
      // IDs should match actual property IDs from advanced_properties.json
      // These will be matched by PropertyRepository.getPropertiesByIds()
      _favorites = [];
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Check if property is favorite
  bool isFavorite(String propertyId) {
    return _favorites.contains(propertyId);
  }

  /// Toggle favorite (optimistic update)
  Future<bool> toggleFavorite(String propertyId) async {
    // Optimistic update
    final wasFavorite = _favorites.contains(propertyId);
    if (wasFavorite) {
      _favorites.remove(propertyId);
    } else {
      _favorites.add(propertyId);
    }
    notifyListeners();

    try {
      // Actual update
      final isFav = await _favoritesService.toggleFavorite(userId, propertyId);
      return isFav;
    } catch (e) {
      // Revert on error
      if (wasFavorite) {
        _favorites.add(propertyId);
      } else {
        _favorites.remove(propertyId);
      }
      notifyListeners();
      debugPrint('❌ Error toggling favorite: $e');
      rethrow;
    }
  }

  /// Add to favorites
  Future<void> addToFavorites(String propertyId) async {
    if (_favorites.contains(propertyId)) return;

    // Optimistic update
    _favorites.add(propertyId);
    notifyListeners();

    try {
      await _favoritesService.addToFavorites(userId, propertyId);
    } catch (e) {
      // Revert on error
      _favorites.remove(propertyId);
      notifyListeners();
      rethrow;
    }
  }

  /// Remove from favorites
  Future<void> removeFromFavorites(String propertyId) async {
    if (!_favorites.contains(propertyId)) return;

    // Optimistic update
    _favorites.remove(propertyId);
    notifyListeners();

    try {
      await _favoritesService.removeFromFavorites(userId, propertyId);
    } catch (e) {
      // Revert on error
      _favorites.add(propertyId);
      notifyListeners();
      rethrow;
    }
  }

  /// Clear all favorites
  Future<void> clearAll() async {
    final oldFavorites = List<String>.from(_favorites);
    
    // Optimistic update
    _favorites.clear();
    notifyListeners();

    try {
      await _favoritesService.clearAllFavorites(userId);
    } catch (e) {
      // Revert on error
      _favorites = oldFavorites;
      notifyListeners();
      rethrow;
    }
  }

  /// Refresh favorites
  Future<void> refresh() async {
    try {
      _favorites = await _favoritesService.getUserFavorites(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error refreshing favorites: $e');
    }
  }
}

