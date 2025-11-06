import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../app/ad_config.dart';
import '../app/advanced_theme.dart';
import 'ad_models.dart';

class AdPromoSlider extends StatefulWidget {
  const AdPromoSlider({super.key});

  @override
  State<AdPromoSlider> createState() => _AdPromoSliderState();
}

class _AdPromoSliderState extends State<AdPromoSlider> {
  List<PromoAd> _promos = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPromos();
  }

  Future<void> _loadPromos() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/ads/promos.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      final promos = jsonList
          .map((json) => PromoAd.fromJson(json))
          .where((promo) => promo.active)
          .toList();
      
      promos.sort((a, b) => a.priority.compareTo(b.priority));
      
      setState(() {
        _promos = promos;
        _isLoading = false;
      });
      
      // Track first impression
      if (_promos.isNotEmpty) {
        _trackImpression(_promos[0]);
      }
    } catch (e) {
      debugPrint('Error loading promos: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _trackImpression(PromoAd promo) {
    // TODO: Integrate with Firebase Analytics
    debugPrint('Ad Impression: ${promo.id} - ${promo.title}');
  }

  void _trackClick(PromoAd promo) {
    // TODO: Integrate with Firebase Analytics
    debugPrint('Ad Click: ${promo.id} - ${promo.title}');
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_promos.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.md,
        vertical: DarYSpacing.sm,
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AdConfig.promoSliderBorderRadius),
            child: CarouselSlider(
              options: CarouselOptions(
                height: AdConfig.promoSliderHeight,
                viewportFraction: 1.0,
                autoPlay: _promos.length > 1,
                autoPlayInterval: const Duration(milliseconds: AdConfig.autoSlideIntervalMs),
                autoPlayAnimationDuration: const Duration(milliseconds: 800),
                autoPlayCurve: Curves.fastOutSlowIn,
                enlargeCenterPage: false,
                scrollDirection: Axis.horizontal,
                reverse: true, // RTL support
                onPageChanged: (index, reason) {
                  setState(() {
                    _currentIndex = index;
                  });
                  _trackImpression(_promos[index]);
                },
              ),
              items: _promos.map((promo) {
                return GestureDetector(
                  onTap: () {
                    _trackClick(promo);
                    _openUrl(promo.targetUrl);
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Image
                      CachedNetworkImage(
                        imageUrl: promo.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: DarYAdvancedColors.surfaceVariant,
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                DarYAdvancedColors.primary,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: DarYAdvancedColors.surfaceVariant,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 48,
                            color: DarYAdvancedColors.textTertiary,
                          ),
                        ),
                      ),
                      
                      // Gradient Overlay
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Title
                      Positioned(
                        bottom: DarYSpacing.md,
                        left: DarYSpacing.md,
                        right: DarYSpacing.md,
                        child: Text(
                          promo.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                                color: Colors.black.withOpacity(0.5),
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          
          // Indicators
          if (_promos.length > 1) ...[
            const SizedBox(height: DarYSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _promos.asMap().entries.map((entry) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _currentIndex == entry.key ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: _currentIndex == entry.key
                        ? DarYAdvancedColors.primary
                        : DarYAdvancedColors.textTertiary.withOpacity(0.3),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0);
  }

  Widget _buildLoadingState() {
    return Container(
      height: AdConfig.promoSliderHeight,
      margin: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.md,
        vertical: DarYSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AdConfig.promoSliderBorderRadius),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            DarYAdvancedColors.primary,
          ),
        ),
      ),
    );
  }
}

