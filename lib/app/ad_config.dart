/// 🎯 Ad Configuration System
/// Centralized control for advertising display modes
library;

enum AdMode {
  promoSlider, // Internal promotional slider
  admobBanner, // Google AdMob banner ads
}

class AdConfig {
  // Current ad mode (switch between promo and AdMob)
  static const AdMode mode = AdMode.promoSlider;
  
  // Auto-slide interval for promo slider (milliseconds)
  static const int autoSlideIntervalMs = 3500;
  
  // AdMob Test IDs (replace with real IDs in production)
  static const String admobAppIdAndroid = 'ca-app-pub-3940256099942544~3347511713';
  static const String admobAppIdIos = 'ca-app-pub-3940256099942544~1458002511';
  static const String admobBannerIdAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String admobBannerIdIos = 'ca-app-pub-3940256099942544/2934735716';
  
  // Promo slider settings
  static const double promoSliderHeight = 180.0;
  static const double promoSliderBorderRadius = 16.0;
  
  // Analytics events
  static const String eventAdImpression = 'ad_impression';
  static const String eventAdClick = 'ad_click';
  
  // Whether to show ads
  static const bool enableAds = true;
}

