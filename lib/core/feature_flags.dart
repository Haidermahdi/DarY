/// 🚩 Feature Flags
/// Control which features are enabled/disabled in the app
library;

class FeatureFlags {
  // Fully functional features ✅
  static const bool authEnabled = true;
  static const bool favoritesEnabled = true;
  static const bool profileEnabled = true;
  static const bool settingsEnabled = true;
  static const bool localizationEnabled = true;
  static const bool propertyDetailsEnabled = true;
  static const bool quickFiltersEnabled = true;
  static const bool searchEnabled = true;
  static const bool myPropertiesEnabled = true;
  static const bool myChatsEnabled = true;
  
  // Features in development 🚧
  static const bool advancedFiltersEnabled = true; // Basic filters work
  static const bool chatEnabled = true; // Basic conversations list works
  static const bool mapViewEnabled = false; // Requires Google Maps API Key
  static const bool addPropertyEnabled = false; // Not implemented yet
  static const bool editPropertyEnabled = false; // Not implemented yet
  static const bool notificationsEnabled = false; // Not fully implemented
  static const bool pushNotificationsEnabled = false; // Needs FCM setup
  
  // Premium features 💎
  static const bool adMobEnabled = false; // Requires AdMob setup
  static const bool analyticsEnabled = true; // Firebase Analytics works
  static const bool crashlyticsEnabled = false; // Not set up yet
  
  // Debug/Dev features 🔧
  static const bool debugModeEnabled = false;
  static const bool performanceOverlayEnabled = false;
  static const bool showTestData = true; // Demo data enabled
  
  /// Check if feature is enabled
  static bool isEnabled(String feature) {
    switch (feature) {
      case 'auth':
        return authEnabled;
      case 'favorites':
        return favoritesEnabled;
      case 'profile':
        return profileEnabled;
      case 'settings':
        return settingsEnabled;
      case 'localization':
        return localizationEnabled;
      case 'propertyDetails':
        return propertyDetailsEnabled;
      case 'quickFilters':
        return quickFiltersEnabled;
      case 'search':
        return searchEnabled;
      case 'myProperties':
        return myPropertiesEnabled;
      case 'myChats':
        return myChatsEnabled;
      case 'advancedFilters':
        return advancedFiltersEnabled;
      case 'chat':
        return chatEnabled;
      case 'mapView':
        return mapViewEnabled;
      case 'addProperty':
        return addPropertyEnabled;
      case 'editProperty':
        return editPropertyEnabled;
      case 'notifications':
        return notificationsEnabled;
      case 'pushNotifications':
        return pushNotificationsEnabled;
      case 'adMob':
        return adMobEnabled;
      case 'analytics':
        return analyticsEnabled;
      case 'crashlytics':
        return crashlyticsEnabled;
      default:
        return false;
    }
  }
  
  /// Get disabled features message
  static String getDisabledMessage(String feature) {
    if (!isEnabled(feature)) {
      return 'هذه الميزة غير متاحة حالياً';
    }
    return '';
  }
}
