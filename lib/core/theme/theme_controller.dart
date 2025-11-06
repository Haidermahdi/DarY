import 'package:flutter/material.dart';
import '../../core/di/injection.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 🎨 Theme Controller
/// Manages app theme mode (System, Light, Dark) with persistent storage

class ThemeController extends ChangeNotifier {
  static const String _themeModeKey = 'theme_mode';
  
  ThemeMode _themeMode = ThemeMode.system;
  bool _isInitialized = false;

  ThemeMode get themeMode => _themeMode;
  bool get isInitialized => _isInitialized;

  /// Initialize theme controller and load saved theme
  Future<void> initialize() async {
    try {
      // Use cached SharedPreferences from DI
      final prefs = getIt<SharedPreferences>();
      await _loadThemeMode(prefs);
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing theme: $e');
      _themeMode = ThemeMode.system;
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Load theme mode from storage
  Future<void> _loadThemeMode(SharedPreferences prefs) async {
    final savedMode = prefs.getString(_themeModeKey);
    if (savedMode != null) {
      _themeMode = _themeModeFromString(savedMode);
    }
  }

  /// Set theme mode and save to storage
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    
    _themeMode = mode;
    try {
      final prefs = getIt<SharedPreferences>();
      await prefs.setString(_themeModeKey, _themeModeToString(mode));
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }
    notifyListeners();
  }

  /// Toggle between Light and Dark (skip System)
  Future<void> toggleTheme() async {
    final newMode = _themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    await setThemeMode(newMode);
  }

  /// Convert ThemeMode to String
  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  /// Convert String to ThemeMode
  ThemeMode _themeModeFromString(String mode) {
    switch (mode) {
      case 'system':
        return ThemeMode.system;
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Get display name for theme mode
  String getThemeModeName(BuildContext context) {
    switch (_themeMode) {
      case ThemeMode.system:
        return 'النظام';
      case ThemeMode.light:
        return 'فاتح';
      case ThemeMode.dark:
        return 'داكن';
    }
  }

  /// Get icon for theme mode
  IconData getThemeModeIcon() {
    switch (_themeMode) {
      case ThemeMode.system:
        return Icons.brightness_auto;
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
    }
  }
}

