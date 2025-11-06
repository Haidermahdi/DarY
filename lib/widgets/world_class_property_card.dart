import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/listing.dart';
import '../app/advanced_theme.dart';
import '../providers/favorites_provider.dart';
import '../core/utils/image_helper.dart';

/// 🏠 World-Class Property Card
/// Beautiful card with image carousel, badges, and details

class WorldClassPropertyCard extends StatefulWidget {
  final Listing listing;
  final VoidCallback onTap;

  const WorldClassPropertyCard({
    super.key,
    required this.listing,
    required this.onTap,
  });

  @override
  State<WorldClassPropertyCard> createState() => _WorldClassPropertyCardState();
}

class _WorldClassPropertyCardState extends State<WorldClassPropertyCard> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatter = NumberFormat('#,###', 'ar');

    return RepaintBoundary(
      child: Hero(
        tag: 'listing_${widget.listing.id}',
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              margin: const EdgeInsets.only(bottom: DarYSpacing.lg),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(DarYRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Carousel
                  _buildImageCarousel(),
                  
                  // Details
                  Padding(
                    padding: const EdgeInsets.all(DarYSpacing.sm), // Reduced from md
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badges
                        if (_hasBadges()) ...[
                          _buildBadges(),
                          const SizedBox(height: DarYSpacing.xs), // Reduced
                        ],
                        
                        // Title
                        Text(
                          widget.listing.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        if (widget.listing.titleEn != null &&
                            widget.listing.titleEn!.isNotEmpty) ...[
                          const SizedBox(height: DarYSpacing.xs),
                          Text(
                            widget.listing.titleEn!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: DarYAdvancedColors.textTertiary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        
                        const SizedBox(height: DarYSpacing.xs), // Reduced
                        
                        // Location
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: DarYAdvancedColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.listing.area ?? widget.listing.city,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: DarYAdvancedColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: DarYSpacing.sm), // Reduced
                        
                        // Price & Type
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '${formatter.format(widget.listing.price)} د.ع',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: DarYAdvancedColors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: DarYSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: DarYSpacing.sm,
                                vertical: DarYSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: DarYAdvancedColors.accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(DarYRadius.md),
                              ),
                              child: Text(
                                widget.listing.type.displayName,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: DarYAdvancedColors.accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: DarYSpacing.sm), // Reduced
                        
                        // Property Details
                        _buildPropertyDetails(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageCarousel() {
    final images = widget.listing.images;
    final favoritesProvider = Provider.of<FavoritesProvider?>(context);
    final isFavorite = favoritesProvider?.isFavorite(widget.listing.id) ?? false;

    if (images.isEmpty) {
      return _buildPlaceholderImage();
    }

    return SizedBox(
      height: 220,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(DarYRadius.xl),
            ),
            child: CarouselSlider(
              items: images.map((url) {
                // Use thumbnail for carousel (600px)
                final thumbnailUrl = ImageHelper.getMediumQualityUrl(url);
                return CachedNetworkImage(
                  imageUrl: thumbnailUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  memCacheWidth: 720, // 2x for better quality on high-DPI screens
                  memCacheHeight: 440,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: DarYAdvancedColors.surfaceVariant,
                    highlightColor: Colors.white.withOpacity(0.5),
                    child: Container(
                      color: DarYAdvancedColors.surfaceVariant,
                    ),
                  ),
                  errorWidget: (context, url, error) => _buildPlaceholderImage(),
                  fadeInDuration: const Duration(milliseconds: 300),
                  fadeOutDuration: const Duration(milliseconds: 200),
                );
              }).toList(),
              options: CarouselOptions(
                height: 220,
                viewportFraction: 1.0,
                autoPlay: images.length > 1,
                autoPlayInterval: const Duration(seconds: 5),
                autoPlayCurve: Curves.easeInOut, // Smoother animation
                enableInfiniteScroll: images.length > 2, // Only if multiple images
                onPageChanged: (index, reason) {
                  if (mounted) {
                    setState(() => _currentImageIndex = index);
                  }
                },
              ),
            ),
          ),
          
          // Image Indicators
          if (images.length > 1)
            Positioned(
              bottom: DarYSpacing.sm,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: images.asMap().entries.map((entry) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: _currentImageIndex == entry.key ? 20 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentImageIndex == entry.key
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                    ),
                  );
                }).toList(),
              ),
            ),
          
          // Favorite Button
          Positioned(
            top: DarYSpacing.sm,
            left: DarYSpacing.sm,
            child: GestureDetector(
              onTap: () async {
                final provider = Provider.of<FavoritesProvider?>(context, listen: false);
                if (provider != null) {
                  try {
                    final wasFavorite = provider.isFavorite(widget.listing.id);
                    await provider.toggleFavorite(widget.listing.id);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          wasFavorite
                              ? 'تمت الإزالة من المفضلة'
                              : 'تمت الإضافة إلى المفضلة',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context)!.errorOccurred),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.all(DarYSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite
                      ? DarYAdvancedColors.error
                      : DarYAdvancedColors.textSecondary,
                  size: 20,
                ),
              ),
            )
                .animate(target: isFavorite ? 1 : 0)
                .scale(duration: 200.ms, curve: Curves.easeOut),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 220,
      decoration: const BoxDecoration(
        color: DarYAdvancedColors.surfaceVariant,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DarYRadius.xl),
        ),
      ),
      child: Center(
        child: Icon(
          Icons.image_not_supported_rounded,
          size: 60,
          color: DarYAdvancedColors.textTertiary.withOpacity(0.3),
        ),
      ),
    );
  }

  bool _hasBadges() {
    return widget.listing.featured ||
        _isNewListing() ||
        widget.listing.verified ||
        widget.listing.source == ListingSource.google;
  }

  bool _isNewListing() {
    final daysSinceCreation = DateTime.now().difference(widget.listing.createdAt).inDays;
    return daysSinceCreation <= 30; // New if less than 30 days old
  }

  Widget _buildBadges() {
    final List<Widget> badges = [];

    if (widget.listing.featured) {
      badges.add(_buildBadge('مميز', DarYAdvancedColors.accent, Icons.star_rounded));
    }
    if (_isNewListing()) {
      badges.add(_buildBadge('جديد', DarYAdvancedColors.info, Icons.fiber_new_rounded));
    }
    if (widget.listing.verified) {
      badges.add(_buildBadge('موثق', DarYAdvancedColors.success, Icons.verified_rounded));
    }

    return Wrap(
      spacing: DarYSpacing.xs,
      runSpacing: DarYSpacing.xs,
      children: badges,
    );
  }

  Widget _buildBadge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(DarYRadius.sm),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        if (widget.listing.bedrooms != null)
          _buildDetailItem(
            Icons.bed_rounded,
            '${widget.listing.bedrooms}',
            'غرف',
          ),
        if (widget.listing.bathrooms != null)
          _buildDetailItem(
            Icons.bathtub_rounded,
            '${widget.listing.bathrooms}',
            'حمامات',
          ),
        if (widget.listing.areaSize != null)
          _buildDetailItem(
            Icons.square_foot_rounded,
            '${widget.listing.areaSize?.toInt()}',
            'م²',
          ),
      ],
    );
  }

  Widget _buildDetailItem(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: DarYAdvancedColors.primary,
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textPrimary,
          ),
        ),
        const SizedBox(width: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: DarYAdvancedColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

