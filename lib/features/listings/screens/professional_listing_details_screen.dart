import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../../app/advanced_theme.dart';
import '../../../app/demo_user.dart';
import '../../../models/listing.dart';
import '../../../data/property_repository.dart';
import '../../../repositories/listings_repo.dart';
import '../../../features/chat/chat_service.dart';
import '../../../providers/auth_provider.dart' as auth;
import '../../../providers/favorites_provider.dart';
import '../../common/empty_state.dart';
import '../widgets/amenities_grid.dart';
import '../widgets/similar_properties_list.dart';
import '../../../core/utils/image_helper.dart';
import '../../../services/firestore_service.dart';
import 'package:intl/intl.dart';

class ProfessionalListingDetailsScreen extends ConsumerStatefulWidget {
  final String listingId;

  const ProfessionalListingDetailsScreen({
    super.key,
    required this.listingId,
  });

  @override
  ConsumerState<ProfessionalListingDetailsScreen> createState() =>
      _ProfessionalListingDetailsScreenState();
}

class _ProfessionalListingDetailsScreenState
    extends ConsumerState<ProfessionalListingDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  GoogleMapController? _mapController;
  int _currentImageIndex = 0;
  bool _isFavorite = false;
  
  // Store the future to prevent rebuilds
  late Future<Listing?> _listingFuture;
  final _propertyRepo = PropertyRepository();
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check favorite status when dependencies change
    final favoritesProvider = provider.Provider.of<FavoritesProvider?>(context, listen: false);
    if (favoritesProvider != null) {
      _isFavorite = favoritesProvider.isFavorite(widget.listingId);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Load listing once in initState - use PropertyRepository which handles fallback
    _listingFuture = _propertyRepo.getPropertyById(widget.listingId);
  }

  // Load listing with fallback strategy (called from build method if needed)
  Future<Listing?> _loadListingWithFallback() async {
    try {
      // Try ListingsRepo (Firestore) first
      final listingsRepo = ref.read(listingsRepoProvider);
      final listing = await listingsRepo.getById(widget.listingId);
      if (listing != null) {
        return listing;
      }
    } catch (e) {
      debugPrint('⚠️ ListingsRepo failed for ${widget.listingId}: $e');
    }
    
    // Fallback to PropertyRepository (which has JSON fallback)
    return await _propertyRepo.getPropertyById(widget.listingId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: FutureBuilder<Listing?>(
        future: _listingFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState(theme);
          }

          if (snapshot.hasError) {
            debugPrint('❌ Error loading listing: ${snapshot.error}');
            return _buildErrorState(theme, snapshot.error.toString());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return _buildErrorState(theme, 'فشل تحميل العقار');
          }

          final listing = snapshot.data!;

          return Scaffold(
            body: CustomScrollView(
              slivers: [
                // App Bar with Images
                _buildSliverAppBar(listing, theme),

                // Content
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price & Type Section
                      _buildPriceSection(listing, theme),

                      // Title & Location
                      _buildTitleSection(listing, theme),

                      // Quick Info
                      _buildQuickInfoSection(listing, theme),

                      const SizedBox(height: 24),

                      // Tabs
                      _buildTabBar(theme),

                      // Tab Content
                      _buildTabContent(listing, theme),

                      // Amenities
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AmenitiesGrid(listing: listing),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
                      
                      const SizedBox(height: DarYSpacing.xl),

                      // Similar Properties
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SimilarPropertiesList(currentListing: listing),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: _buildBottomBar(theme, listing),
          );
        },
      ),
    );
  }

  Widget _buildSliverAppBar(Listing listing, ThemeData theme) {
    final images = listing.images;

    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      backgroundColor: DarYAdvancedColors.primary,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Colors.white,
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: DarYAdvancedColors.primary, size: 20),
            onPressed: () => context.pop(),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: Icon(
                Icons.share_rounded,
                color: DarYAdvancedColors.primary,
                size: 20,
              ),
              onPressed: () {
                // TODO: Share functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('مشاركة قريباً')),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : DarYAdvancedColors.primary,
                size: 20,
              ),
              onPressed: () async {
                final favoritesProvider = provider.Provider.of<FavoritesProvider?>(context, listen: false);
                if (favoritesProvider != null) {
                  try {
                    await favoritesProvider.toggleFavorite(widget.listingId);
                    setState(() {
                      _isFavorite = favoritesProvider.isFavorite(widget.listingId);
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(_isFavorite ? 'تمت الإضافة للمفضلة' : 'تمت الإزالة من المفضلة'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('حدث خطأ أثناء تحديث المفضلة')),
                      );
                    }
                  }
                }
              },
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (images.isNotEmpty)
              CarouselSlider(
                options: CarouselOptions(
                  height: double.infinity,
                  viewportFraction: 1.0,
                  autoPlay: images.length > 1,
                  autoPlayInterval: const Duration(seconds: 5),
                  onPageChanged: (index, reason) {
                    setState(() {
                      _currentImageIndex = index;
                    });
                  },
                ),
                items: images.map((imageUrl) {
                  // Use high-quality image for details page (1200px)
                  final highQualityUrl = ImageHelper.getHighQualityUrl(imageUrl);
                  return Hero(
                    tag: 'listing_${listing.id}',
                    child: CachedNetworkImage(
                      imageUrl: highQualityUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: DarYAdvancedColors.greyLight,
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(DarYAdvancedColors.primary),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: DarYAdvancedColors.greyLight,
                        child: Icon(
                          Icons.image_not_supported,
                          size: 64,
                          color: DarYAdvancedColors.grey,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              )
            else
              Container(
                color: DarYAdvancedColors.greyLight,
                child: Icon(
                  Icons.home_work_outlined,
                  size: 100,
                  color: DarYAdvancedColors.grey,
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

            // Image Counter
            if (images.length > 1)
              Positioned(
                bottom: 20,
                left: 20,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.photo_library_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${_currentImageIndex + 1}/${images.length}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Badges
            Positioned(
              top: 80,
              right: 20,
              child: _buildBadges(listing),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadges(Listing listing) {
    final badges = <Widget>[];

    if (listing.featured) {
      badges.add(_buildBadge('مميز', DarYAdvancedColors.featured, Icons.star_rounded));
    }

    if (listing.verified) {
      badges.add(
          _buildBadge('موثق', DarYAdvancedColors.verified, Icons.verified_rounded));
    }

    if (listing.source == ListingSource.google) {
      badges.add(_buildBadge('Google', DarYAdvancedColors.info, Icons.public_rounded));
    }

    final daysSinceCreation =
        DateTime.now().difference(listing.createdAt).inDays;
    if (daysSinceCreation <= 7) {
      badges.add(_buildBadge('جديد', DarYAdvancedColors.newBadge, Icons.fiber_new_rounded));
    }

    if (badges.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: badges
          .map((badge) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: badge,
              ))
          .toList(),
    ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2, end: 0);
  }

  Widget _buildBadge(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection(Listing listing, ThemeData theme) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatPrice(listing.price),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: DarYAdvancedColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'دينار عراقي',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: DarYAdvancedColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: listing.type == ListingType.sale
                    ? DarYAdvancedColors.info.withOpacity(0.15)
                    : DarYAdvancedColors.warning.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    listing.type == ListingType.sale
                        ? Icons.sell_rounded
                        : Icons.key_rounded,
                    color: listing.type == ListingType.sale
                        ? DarYAdvancedColors.info
                        : DarYAdvancedColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    listing.type == ListingType.sale ? 'للبيع' : 'للإيجار',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: listing.type == ListingType.sale
                          ? DarYAdvancedColors.info
                          : DarYAdvancedColors.warning,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn().slideY(begin: -0.1, end: 0),
    );
  }

  Widget _buildTitleSection(Listing listing, ThemeData theme) {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              listing.title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (listing.titleEn != null) ...[
              const SizedBox(height: 8),
              Text(
                listing.titleEn!,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: DarYAdvancedColors.textGrey,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: DarYAdvancedColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${listing.city}${listing.area != null ? ' - ${listing.area}' : ''}${listing.locationText != null ? ' - ${listing.locationText}' : ''}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: DarYAdvancedColors.textGrey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.remove_red_eye_rounded,
                  color: DarYAdvancedColors.textGrey,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '${listing.viewCount} مشاهدة',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: DarYAdvancedColors.textGrey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(delay: 100.ms).slideY(begin: -0.1, end: 0),
    );
  }

  Widget _buildQuickInfoSection(Listing listing, ThemeData theme) {
    final info = <Map<String, dynamic>>[];

    if (listing.bedrooms != null) {
      info.add({
        'icon': Icons.bed_rounded,
        'label': '${listing.bedrooms} غرف',
      });
    }

    if (listing.bathrooms != null) {
      info.add({
        'icon': Icons.bathroom_rounded,
        'label': '${listing.bathrooms} حمام',
      });
    }

    if (listing.areaSize != null) {
      info.add({
        'icon': Icons.square_foot_rounded,
        'label': '${listing.areaSize!.toStringAsFixed(0)} م²',
      });
    }

    if (listing.hasParking) {
      info.add({
        'icon': Icons.local_parking_rounded,
        'label': 'موقف',
      });
    }

    if (listing.hasAC) {
      info.add({
        'icon': Icons.ac_unit_rounded,
        'label': 'تكييف',
      });
    }

    if (listing.furnished) {
      info.add({
        'icon': Icons.chair_rounded,
        'label': 'مفروش',
      });
    }

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DarYAdvancedColors.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Wrap(
          spacing: 24,
          runSpacing: 16,
          children: info.map((item) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item['icon'],
                  color: DarYAdvancedColors.primary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  item['label'],
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.95, 0.95)),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.greyLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: DarYAdvancedColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: DarYAdvancedColors.textGrey,
        labelStyle: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
        tabs: const [
          Tab(text: 'التفاصيل'),
          Tab(text: 'الموقع'),
          Tab(text: 'التواصل'),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildTabContent(Listing listing, ThemeData theme) {
    return SizedBox(
      height: 500,
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailsTab(listing, theme),
          _buildMapTab(listing, theme),
          _buildContactTab(listing, theme),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(Listing listing, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الوصف',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            listing.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.8,
              color: DarYAdvancedColors.textDark,
            ),
          ),
          if (listing.amenities.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'المميزات',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: listing.amenities.map((amenity) {
                return Chip(
                  label: Text(amenity),
                  backgroundColor: DarYAdvancedColors.primary.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: DarYAdvancedColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  avatar: Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: DarYAdvancedColors.primary,
                  ),
                );
              }).toList(),
            ),
          ],
          if (listing.buildYear != null) ...[
            const SizedBox(height: 24),
            _buildInfoRow(
              icon: Icons.calendar_today_rounded,
              label: 'سنة البناء',
              value: listing.buildYear!,
              theme: theme,
            ),
          ],
          const SizedBox(height: 16),
          _buildInfoRow(
            icon: Icons.category_rounded,
            label: 'نوع العقار',
            value: listing.propertyType.displayName,
            theme: theme,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: DarYAdvancedColors.grey.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: DarYAdvancedColors.primary),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: DarYAdvancedColors.textGrey,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapTab(Listing listing, ThemeData theme) {
    if (listing.latitude == null || listing.longitude == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off_rounded,
              size: 64,
              color: DarYAdvancedColors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'الموقع غير متوفر',
              style: theme.textTheme.titleMedium?.copyWith(
                color: DarYAdvancedColors.textGrey,
              ),
            ),
          ],
        ),
      );
    }

    final location = LatLng(listing.latitude!, listing.longitude!);

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Static map image from Google Maps Static API
                  Image.network(
                    'https://maps.googleapis.com/maps/api/staticmap?center=${listing.latitude},${listing.longitude}&zoom=15&size=600x400&markers=color:red%7C${listing.latitude},${listing.longitude}&key=AIzaSyD8xYqS0P3RYXxN4C1uJbxN3Z5q_Y8_B9Y',
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: DarYAdvancedColors.greyLight,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.map_rounded,
                              size: 64,
                              color: DarYAdvancedColors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'الخريطة غير متوفرة حالياً',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: DarYAdvancedColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Overlay to make it look more map-like
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: DarYAdvancedColors.primary.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _copyCoordinates(listing);
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('نسخ الإحداثيات'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    _openInMaps(listing);
                  },
                  icon: const Icon(Icons.directions_rounded, size: 18),
                  label: const Text('الاتجاهات'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildContactTab(Listing listing, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: DarYAdvancedColors.primary.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: DarYAdvancedColors.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.person_rounded,
                    size: 40,
                    color: DarYAdvancedColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'المالك',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'معلومات الاتصال',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: DarYAdvancedColors.textGrey,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn().scale(),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _makePhoneCall(listing);
            },
            icon: const Icon(Icons.phone_rounded),
            label: const Text('اتصال هاتفي'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              _openWhatsApp(listing);
            },
            icon: Icon(Icons.chat_rounded, color: Colors.green[700]),
            label: Text(
              'واتساب',
              style: TextStyle(color: Colors.green[700]),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: BorderSide(color: Colors.green[700]!),
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              _startChat(listing);
            },
            icon: const Icon(Icons.message_rounded, color: DarYAdvancedColors.primary),
            label: const Text(
              'محادثة سريعة',
              style: TextStyle(color: DarYAdvancedColors.primary),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: DarYAdvancedColors.primary),
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme, Listing listing) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  _makePhoneCall(listing);
                },
                icon: const Icon(Icons.phone_rounded),
                label: const Text('اتصل الآن'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(DarYAdvancedColors.primary),
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, [String? errorMessage]) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل العقار'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: DarYAdvancedColors.primary),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 80,
                color: DarYAdvancedColors.error,
              ),
              const SizedBox(height: 24),
              Text(
                errorMessage ?? 'فشل تحميل العقار',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: DarYAdvancedColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'لم نتمكن من تحميل بيانات العقار.\nيرجى المحاولة مرة أخرى أو العودة للصفحة السابقة.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: DarYAdvancedColors.textGrey,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  // Retry loading
                  setState(() {
                    _listingFuture = _propertyRepo.getPropertyById(widget.listingId);
                  });
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DarYAdvancedColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _listingFuture = _propertyRepo.getPropertyById(widget.listingId);
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => context.pop(),
                child: const Text('العودة للخلف'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)} مليون';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)} ألف';
    } else {
      return price.toStringAsFixed(0);
    }
  }

  void _copyCoordinates(Listing listing) {
    // TODO: Implement copy to clipboard
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'تم نسخ الإحداثيات: ${listing.latitude}, ${listing.longitude}'),
      ),
    );
  }

  void _openInMaps(Listing listing) async {
    final url =
        'https://www.google.com/maps/search/?api=1&query=${listing.latitude},${listing.longitude}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _makePhoneCall(Listing listing) async {
    try {
      // Get owner phone from Firestore
      final firestoreService = FirestoreService();
      final ownerDoc = await firestoreService.getDoc('users', listing.ownerId);
      
      String? phone;
      if (ownerDoc.exists) {
        final ownerData = ownerDoc.data() as Map<String, dynamic>?;
        phone = ownerData?['phone'] as String?;
      }
      
      // Fallback to default if no phone found
      if (phone == null || phone.isEmpty) {
        phone = '+9647801234567';
      } else {
        // Ensure phone has + prefix
        if (!phone.startsWith('+')) {
          phone = '+$phone';
        }
      }
      
      final url = 'tel:$phone';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      }
    } catch (e) {
      debugPrint('Error making phone call: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح تطبيق الهاتف')),
        );
      }
    }
  }

  Future<void> _openWhatsApp(Listing listing) async {
    try {
      // Get owner phone from Firestore
      final firestoreService = FirestoreService();
      final ownerDoc = await firestoreService.getDoc('users', listing.ownerId);
      
      String? phone;
      if (ownerDoc.exists) {
        final ownerData = ownerDoc.data() as Map<String, dynamic>?;
        phone = ownerData?['phone'] as String?;
      }
      
      // Fallback to default if no phone found
      if (phone == null || phone.isEmpty) {
        phone = '9647801234567';
      } else {
        // Remove + prefix for WhatsApp
        phone = phone.replaceAll('+', '');
      }
      
      final message = 'مرحباً، أنا مهتم بعقاركم: ${listing.title}';
      final url = 'https://wa.me/$phone?text=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error opening WhatsApp: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح واتساب')),
        );
      }
    }
  }

  Future<void> _startChat(Listing listing) async {
    try {
      // Get current user ID from AuthProvider (with demo fallback)
      final authProvider = provider.Provider.of<auth.AuthProvider>(context, listen: false);
      final currentUid = authProvider.isLoggedIn 
          ? authProvider.userId 
          : 'demo-user-001'; // Always use demo user if not logged in
      
      debugPrint('🔵 Starting chat:');
      debugPrint('   - isLoggedIn: ${authProvider.isLoggedIn}');
      debugPrint('   - Current UID: $currentUid');
      debugPrint('   - Owner: ${listing.ownerId}');
      debugPrint('   - Property: ${listing.id}');
      
      final chatService = ChatService();
      
      // Get or create conversation (pass userId explicitly)
      final conversationId = await chatService.getOrCreateConversation(
        currentUserId: currentUid,
        ownerId: listing.ownerId,
        propertyId: listing.id,
        propertyTitle: listing.title,
        propertyImage: listing.images.isNotEmpty ? listing.images.first : null,
      );
      
      debugPrint('✅ Conversation created/found: $conversationId');
      
      if (mounted) {
        // Navigate directly to chat thread
        context.push('/chat/thread/$conversationId');
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم فتح المحادثة'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Error starting chat: $e');
      debugPrint('   Stack trace: ${StackTrace.current}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: ${e.toString()}'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

