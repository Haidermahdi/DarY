import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../app/advanced_theme.dart';
import '../../../models/listing.dart';
import '../../../core/utils/image_helper.dart';

/// 🏠 Similar Properties List
/// Horizontal scrollable list of similar properties

class SimilarPropertiesList extends StatelessWidget {
  final Listing currentListing;

  const SimilarPropertiesList({
    super.key,
    required this.currentListing,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Listing>>(
      future: _loadSimilarProperties(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final similarProperties = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'عقارات مشابهة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: DarYAdvancedColors.textDark,
              ),
            ),
            const SizedBox(height: DarYSpacing.md),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: similarProperties.length,
                separatorBuilder: (_, __) => const SizedBox(width: DarYSpacing.md),
                itemBuilder: (context, index) {
                  final listing = similarProperties[index];
                  return _SimilarPropertyCard(
                    listing: listing,
                    onTap: () {
                      // Navigate to this property's details
                      context.go('/listing/${listing.id}');
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<List<Listing>> _loadSimilarProperties() async {
    try {
      // Load all properties
      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/advanced_properties.json');
      } catch (e) {
        jsonString = await rootBundle.loadString('assets/seed_data.json');
      }

      final jsonData = json.decode(jsonString);
      final jsonList = jsonData is List ? jsonData : (jsonData['properties'] as List);

      final allListings = jsonList.map((json) {
        return Listing.fromJson(json);
      }).toList();

      // Filter similar properties
      final similar = allListings.where((listing) {
        // Exclude current property
        if (listing.id == currentListing.id) return false;

        // Same type
        if (listing.type != currentListing.type) return false;

        // Similar price range (±30%)
        final currentPrice = currentListing.price > 0 
            ? currentListing.price 
            : currentListing.rentPrice ?? 0;
        final listingPrice = listing.price > 0 
            ? listing.price 
            : listing.rentPrice ?? 0;
        
        if (currentPrice > 0 && listingPrice > 0) {
          final priceRatio = listingPrice / currentPrice;
          if (priceRatio < 0.7 || priceRatio > 1.3) return false;
        }

        return true;
      }).take(5).toList();

      return similar;
    } catch (e) {
      debugPrint('Error loading similar properties: $e');
      return [];
    }
  }
}

class _SimilarPropertyCard extends StatelessWidget {
  final Listing listing;
  final VoidCallback onTap;

  const _SimilarPropertyCard({
    required this.listing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final price = listing.price > 0 ? listing.price : listing.rentPrice ?? 0;
    final priceText = price > 0 
        ? (listing.price > 0 
            ? '${(price / 1000000).toStringAsFixed(0)} مليون د.ع' 
            : '${(price / 1000).toStringAsFixed(0)} ألف د.ع/شهر')
        : 'السعر غير محدد';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DarYRadius.lg),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(DarYRadius.lg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(DarYRadius.lg),
              ),
              child: listing.images.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: ImageHelper.getPlaceholderUrl(listing.images.first),
                      width: double.infinity,
                      height: 110,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: DarYAdvancedColors.greyLight,
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: DarYAdvancedColors.greyLight,
                        child: const Icon(
                          Icons.home_rounded,
                          size: 40,
                          color: DarYAdvancedColors.grey,
                        ),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 110,
                      color: DarYAdvancedColors.greyLight,
                      child: const Icon(
                        Icons.home_rounded,
                        size: 40,
                        color: DarYAdvancedColors.grey,
                      ),
                    ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(DarYSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: DarYAdvancedColors.textDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 12,
                        color: DarYAdvancedColors.textSecondary,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          listing.address,
                          style: const TextStyle(
                            fontSize: 11,
                            color: DarYAdvancedColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    priceText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: DarYAdvancedColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

