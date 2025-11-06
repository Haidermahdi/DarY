import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/listing.dart';
import '../../../app/theme.dart';
import 'package:intl/intl.dart';

class ProfessionalListingCard extends StatefulWidget {
  final Listing listing;
  final VoidCallback onTap;

  const ProfessionalListingCard({
    super.key,
    required this.listing,
    required this.onTap,
  });

  @override
  State<ProfessionalListingCard> createState() =>
      _ProfessionalListingCardState();
}

class _ProfessionalListingCardState extends State<ProfessionalListingCard> {
  int _currentImageIndex = 0;
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatter = NumberFormat.compact(locale: 'ar');

    return Hero(
      tag: 'listing_${widget.listing.id}',
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📸 Image Carousel
            _buildImageCarousel(theme),

            // 📄 Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Badges Row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.listing.title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (widget.listing.titleEn != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.listing.titleEn!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: DarYColors.textGrey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildBadges(),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 📍 Location
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: DarYColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${widget.listing.city}${widget.listing.area != null ? ' - ${widget.listing.area}' : ''}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: DarYColors.textGrey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 💰 Price & Type
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: DarYColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _formatPrice(widget.listing.price),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'د.ع',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: widget.listing.type == ListingType.sale
                              ? DarYColors.info.withOpacity(0.1)
                              : DarYColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.listing.type == ListingType.sale
                              ? 'للبيع'
                              : 'للإيجار',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: widget.listing.type == ListingType.sale
                                ? DarYColors.info
                                : DarYColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        widget.listing.propertyType.displayName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: DarYColors.textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 🏠 Property Details
                  _buildPropertyDetails(theme),
                ],
              ),
            ),
          ],
        ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildImageCarousel(ThemeData theme) {
    final images = widget.listing.images;

    if (images.isEmpty) {
      return _buildPlaceholderImage(theme);
    }

    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: CarouselSlider(
            options: CarouselOptions(
              height: 220,
              viewportFraction: 1.0,
              autoPlay: images.length > 1,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              autoPlayCurve: Curves.fastOutSlowIn,
              onPageChanged: (index, reason) {
                setState(() {
                  _currentImageIndex = index;
                });
              },
            ),
            items: images.map((imageUrl) {
              return CachedNetworkImage(
                imageUrl: imageUrl,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: DarYColors.greyLight,
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        DarYColors.primary,
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => _buildPlaceholderImage(theme),
              );
            }).toList(),
          ),
        ),

        // Image Counter
        if (images.length > 1)
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.photo_library_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_currentImageIndex + 1}/${images.length}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Favorite Button
        Positioned(
          top: 12,
          left: 12,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _isFavorite = !_isFavorite;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : DarYColors.grey,
                size: 20,
              ),
            ).animate(target: _isFavorite ? 1 : 0).scale(
                  duration: 200.ms,
                  curve: Curves.easeInOut,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderImage(ThemeData theme) {
    return Container(
      height: 220,
      decoration: const BoxDecoration(
        color: DarYColors.greyLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.home_work_outlined,
              size: 64,
              color: DarYColors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              'لا توجد صور',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: DarYColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadges() {
    final badges = <Widget>[];

    if (widget.listing.featured) {
      badges.add(_buildBadge(
        'مميز',
        DarYColors.featured,
        Icons.star_rounded,
      ));
    }

    if (widget.listing.verified) {
      badges.add(_buildBadge(
        'موثق',
        DarYColors.verified,
        Icons.verified_rounded,
      ));
    }

    if (widget.listing.source == ListingSource.google) {
      badges.add(_buildBadge(
        'Google',
        DarYColors.info,
        Icons.public_rounded,
      ));
    }

    // Check if listing is new (created within last 7 days)
    final daysSinceCreation =
        DateTime.now().difference(widget.listing.createdAt).inDays;
    if (daysSinceCreation <= 7) {
      badges.add(_buildBadge(
        'جديد',
        DarYColors.newBadge,
        Icons.fiber_new_rounded,
      ));
    }

    if (badges.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: badges.map((badge) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: badge,
        );
      }).toList(),
    );
  }

  Widget _buildBadge(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyDetails(ThemeData theme) {
    final details = <Widget>[];

    if (widget.listing.bedrooms != null) {
      details.add(_buildDetailItem(
        Icons.bed_rounded,
        '${widget.listing.bedrooms} غرف',
        theme,
      ));
    }

    if (widget.listing.bathrooms != null) {
      details.add(_buildDetailItem(
        Icons.bathroom_rounded,
        '${widget.listing.bathrooms} حمام',
        theme,
      ));
    }

    if (widget.listing.areaSize != null) {
      details.add(_buildDetailItem(
        Icons.square_foot_rounded,
        '${widget.listing.areaSize!.toStringAsFixed(0)} م²',
        theme,
      ));
    }

    if (widget.listing.hasParking) {
      details.add(_buildDetailItem(
        Icons.local_parking_rounded,
        'موقف',
        theme,
      ));
    }

    if (details.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: details,
    );
  }

  Widget _buildDetailItem(IconData icon, String label, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 18,
          color: DarYColors.primary,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: DarYColors.textDark,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)}M';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)}K';
    } else {
      return price.toStringAsFixed(0);
    }
  }
}

