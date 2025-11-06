import 'package:flutter/material.dart';
import '../../core/di/injection.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 🌍 Locale Controller
/// Manages app language and persists user preference

class LocaleController extends ChangeNotifier {
  Locale _locale = const Locale('ar'); // Default to Arabic

  Locale get locale => _locale;

  /// Initialize locale from storage
  Future<void> initialize() async {
    await _loadLocale();
  }

  /// Load saved locale
  Future<void> _loadLocale() async {
    try {
      // Use cached SharedPreferences if available
      final prefs = getIt<SharedPreferences>();
      final languageCode = prefs.getString('locale') ?? 'ar';
      _locale = Locale(languageCode);
      notifyListeners();
    } catch (e) {
      // Fallback: use default locale
      _locale = const Locale('ar');
      debugPrint('Error loading locale: $e');
    }
  }

  /// Change locale and save preference
  Future<void> setLocale(Locale newLocale) async {
    if (_locale == newLocale) return;

    _locale = newLocale;
    notifyListeners();

    try {
      final prefs = getIt<SharedPreferences>();
      await prefs.setString('locale', newLocale.languageCode);
    } catch (e) {
      debugPrint('Error saving locale: $e');
    }
  }

  /// Toggle between Arabic and English
  Future<void> toggleLocale() async {
    final newLocale = _locale.languageCode == 'ar' 
        ? const Locale('en') 
        : const Locale('ar');
    await setLocale(newLocale);
  }

  /// Check if current locale is RTL
  bool get isRTL => _locale.languageCode == 'ar';

  /// Get text direction
  TextDirection get textDirection => isRTL ? TextDirection.rtl : TextDirection.ltr;
}

