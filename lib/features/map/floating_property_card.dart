import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/listing.dart';
import '../../app/advanced_theme.dart';

/// 🏠 Floating Property Card for Map View
/// Shows when marker is tapped

class FloatingPropertyCard extends StatelessWidget {
  final Listing listing;
  final VoidCallback onTap;
  final VoidCallback? onClose;

  const FloatingPropertyCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatter = NumberFormat('#,###', 'ar');

    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(DarYSpacing.md),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(DarYRadius.xl),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 6,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(DarYRadius.xl),
                ),
                child: Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: listing.images.isNotEmpty
                          ? listing.images.first
                          : 'https://via.placeholder.com/400x200',
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: DarYAdvancedColors.surfaceVariant,
                        highlightColor: Colors.white.withOpacity(0.5),
                        child: Container(
                          height: 160,
                          color: DarYAdvancedColors.surfaceVariant,
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                          Container(
                        height: 160,
                        color: DarYAdvancedColors.surfaceVariant,
                        child: const Icon(
                          Icons.home_work_outlined,
                          size: 50,
                          color: Colors.white54,
                        ),
                      ),
                    ),

                    // Close button
                    if (onClose != null)
                      Positioned(
                        top: DarYSpacing.sm,
                        left: DarYSpacing.sm,
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: onClose,
                            customBorder: const CircleBorder(),
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Badges
                    Positioned(
                      top: DarYSpacing.sm,
                      right: DarYSpacing.sm,
                      child: _buildBadges(),
                    ),
                  ],
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(DarYSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      listing.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: DarYSpacing.xs),

                    // Location
                    if (listing.area != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: DarYAdvancedColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${listing.area}, ${listing.city}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: DarYAdvancedColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: DarYSpacing.sm),

                    // Price & Type
                    Row(
                      children: [
                        // Price
                        Expanded(
                          child: Text(
                            'IQD ${formatter.format(listing.price)}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: DarYAdvancedColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // Type badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DarYSpacing.sm,
                            vertical: DarYSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: listing.type == ListingType.sale
                                ? DarYAdvancedColors.error.withOpacity(0.1)
                                : DarYAdvancedColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(DarYRadius.sm),
                          ),
                          child: Text(
                            listing.type.displayName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: listing.type == ListingType.sale
                                  ? DarYAdvancedColors.error
                                  : DarYAdvancedColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: DarYSpacing.sm),

                    // Details
                    Row(
                      children: [
                        if (listing.bedrooms != null) ...[
                          _buildDetail(
                            Icons.bed_outlined,
                            '${listing.bedrooms}',
                          ),
                          const SizedBox(width: DarYSpacing.md),
                        ],
                        if (listing.bathrooms != null) ...[
                          _buildDetail(
                            Icons.bathroom_outlined,
                            '${listing.bathrooms}',
                          ),
                          const SizedBox(width: DarYSpacing.md),
                        ],
                        if (listing.areaSize != null)
                          _buildDetail(
                            Icons.square_foot_outlined,
                            '${listing.areaSize!.toInt()}م²',
                          ),
                      ],
                    ),

                    const SizedBox(height: DarYSpacing.md),

                    // View Details Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DarYAdvancedColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: DarYSpacing.sm,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(DarYRadius.md),
                          ),
                        ),
                        child: const Text('عرض التفاصيل'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .slideY(begin: 0.3, end: 0, duration: 300.ms, curve: Curves.easeOut)
        .fadeIn(duration: 200.ms);
  }

  Widget _buildBadges() {
    final badges = <Widget>[];

    if (listing.featured) {
      badges.add(_buildBadge('⭐ مميز', DarYAdvancedColors.accent));
    }

    if (listing.verified) {
      badges.add(_buildBadge('✓ موثق', DarYAdvancedColors.success));
    }

    if (badges.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: DarYSpacing.xs,
      runSpacing: DarYSpacing.xs,
      children: badges,
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        borderRadius: BorderRadius.circular(DarYRadius.sm),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetail(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 18,
          color: DarYAdvancedColors.textSecondary,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: DarYAdvancedColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

