/// 🎯 App Constants
/// Global constants used across the app
library;

class AppConstants {
  // App Info
  static const String appName = 'داري | DarY';
  static const String appNameAr = 'داري';
  static const String appNameEn = 'DarY';
  static const String appVersion = '1.0.0';
  
  // Demo Credentials
  static const String demoEmail = 'user@dary.app';
  static const String demoPassword = '123456';
  static const String demoUserId = 'demo-user-001';
  static const String demoUserName = 'مستخدم تجريبي';
  static const String demoUserPhone = '+9647801234567';
  
  // Firestore Collections
  static const String usersCollection = 'users';
  static const String propertiesCollection = 'properties';
  static const String conversationsCollection = 'conversations';
  static const String messagesCollection = 'messages';
  static const String requestsCollection = 'requests';
  
  // Storage Paths
  static const String propertiesStorage = 'properties';
  static const String profilesStorage = 'profiles';
  static const String thumbsStorage = 'thumbs';
  
  // Image Sizes
  static const int thumbnailSize = 600;
  static const int fullImageSize = 1200;
  
  // Performance Targets
  static const int targetTTFI = 1200; // ms
  static const int targetFPS = 60;
  static const double maxShadowBlur = 6.0;
  
  // Debounce/Throttle Durations
  static const int searchDebounceMs = 300;
  static const int cameraDebounceMs = 200;
  static const int analyticsThrottleMs = 1000;
  
  // Map Defaults
  static const double defaultMapZoom = 12.0;
  static const double basraLatitude = 30.5085;
  static const double basraLongitude = 47.7833;
  
  // Pagination
  static const int propertiesPerPage = 20;
  static const int messagesPerPage = 50;
  
  // Plans & Quotas
  static const int freePlanListingQuota = 3;
  static const int proPlanListingQuota = 20;
  static const int agencyPlanListingQuota = 100;
}

