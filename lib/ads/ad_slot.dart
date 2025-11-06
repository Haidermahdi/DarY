import 'package:flutter/material.dart';
import '../app/ad_config.dart';
import 'ad_promo_slider.dart';

/// 🎯 Unified Ad Slot Widget
/// Switches between Promo Slider and AdMob Banner based on AdConfig.mode

class AdSlot extends StatelessWidget {
  const AdSlot({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AdConfig.enableAds) {
      return const SizedBox.shrink();
    }

    switch (AdConfig.mode) {
      case AdMode.promoSlider:
        return const AdPromoSlider();
      
      case AdMode.admobBanner:
        // TODO: Implement AdMob Banner
        // return const AdMobBanner();
        return Container(
          height: 60,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'AdMob Banner Placeholder\n(Implement with google_mobile_ads)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ),
        );
    }
  }
}

