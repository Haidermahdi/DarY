import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../app/theme.dart';
import '../../../repositories/listings_repo.dart';
import '../../../models/listing.dart';
import '../widgets/professional_listing_card.dart';
import '../widgets/professional_filters_sheet.dart';
import '../screens/listings_screen.dart';
import '../../common/empty_state.dart';

enum ViewMode { list, map }

final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.list);
final searchQueryProvider = StateProvider<String>((ref) => '');

class ProfessionalListingsScreen extends ConsumerStatefulWidget {
  const ProfessionalListingsScreen({super.key});

  @override
  ConsumerState<ProfessionalListingsScreen> createState() =>
      _ProfessionalListingsScreenState();
}

class _ProfessionalListingsScreenState
    extends ConsumerState<ProfessionalListingsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewMode = ref.watch(viewModeProvider);
    final filters = ref.watch(listingsFiltersProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final listingsRepo = ref.watch(listingsRepoProvider);

    // Apply search query to filters
    final effectiveFilters = filters?.copyWith(searchQuery: searchQuery) ??
        ListingsFilters(searchQuery: searchQuery);

    final listingsStream = listingsRepo.fetch(filters: effectiveFilters);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 🔍 Search Bar Header
            _buildSearchHeader(theme),
            
            // Toggle & Quick Filters
            _buildQuickFiltersBar(theme),

            // Content Area
            Expanded(
              child: StreamBuilder<List<Listing>>(
                stream: listingsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingState(theme);
                  }

                  if (snapshot.hasError) {
                    return _buildErrorState(theme, snapshot.error.toString());
                  }

                  final listings = snapshot.data ?? [];

                  if (listings.isEmpty) {
                    return _buildEmptyState(theme);
                  }

                  return viewMode == ViewMode.list
                      ? _buildListView(listings, theme)
                      : _buildMapView(listings, theme);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔍 Search Header
  Widget _buildSearchHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Search Field
          Expanded(
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: DarYColors.primary.withValues(alpha: 0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  ref.read(searchQueryProvider.notifier).state = value;
                },
                decoration: InputDecoration(
                  hintText: 'ابحث عن عقار أو منطقة...',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: DarYColors.grey,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: DarYColors.primary,
                    size: 24,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear_rounded,
                            color: DarYColors.grey,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(searchQueryProvider.notifier).state = '';
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.2, end: 0),
          ),
          const SizedBox(width: 12),
          // Location Button
          _buildIconButton(
            icon: Icons.location_on_rounded,
            onTap: () {
              // TODO: Implement location picker
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('اختيار الموقع قريباً')),
              );
            },
            theme: theme,
          ).animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.5, 0.5)),
        ],
      ),
    );
  }

  // 🎚️ Quick Filters Bar
  Widget _buildQuickFiltersBar(ThemeData theme) {
    final viewMode = ref.watch(viewModeProvider);
    final filters = ref.watch(listingsFiltersProvider);
    final hasActiveFilters = filters != null &&
        (filters.type != null ||
            filters.propertyType != null ||
            filters.priceMin != null ||
            filters.priceMax != null);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Filter Button
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const ProfessionalFiltersSheet(),
                );
              },
              icon: Badge(
                isLabelVisible: hasActiveFilters,
                backgroundColor: DarYColors.accent,
                child: const Icon(Icons.tune_rounded, size: 20),
              ),
              label: const Text('فلتر'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
              ),
            ).animate().fadeIn(delay: 150.ms).slideY(begin: -0.3, end: 0),
          ),
          const SizedBox(width: 12),
          // View Toggle
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: DarYColors.primary.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                _buildViewToggleButton(
                  icon: Icons.view_list_rounded,
                  isSelected: viewMode == ViewMode.list,
                  onTap: () {
                    ref.read(viewModeProvider.notifier).state = ViewMode.list;
                  },
                  theme: theme,
                ),
                _buildViewToggleButton(
                  icon: Icons.map_rounded,
                  isSelected: viewMode == ViewMode.map,
                  onTap: () {
                    ref.read(viewModeProvider.notifier).state = ViewMode.map;
                  },
                  theme: theme,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
        ],
      ),
    );
  }

  Widget _buildViewToggleButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? DarYColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 22,
          color: isSelected ? Colors.white : DarYColors.grey,
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return Material(
      color: DarYColors.primary,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: DarYColors.primary.withValues(alpha: 0.3),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }

  // 📋 List View
  Widget _buildListView(List<Listing> listings, ThemeData theme) {
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: listings.length,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: ProfessionalListingCard(
                  listing: listings[index],
                  onTap: () {
                    context.push('/listing/${listings[index].id}');
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 🗺️ Map View
  Widget _buildMapView(List<Listing> listings, ThemeData theme) {
    final Set<Marker> markers = {};
    
    for (final listing in listings) {
      if (listing.latitude != null && listing.longitude != null) {
        markers.add(
          Marker(
            markerId: MarkerId(listing.id),
            position: LatLng(listing.latitude!, listing.longitude!),
            infoWindow: InfoWindow(
              title: listing.title,
              snippet: '${listing.price.toStringAsFixed(0)} د.ع',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueGreen,
            ),
          ),
        );
      }
    }

    final LatLng initialPosition = listings.isNotEmpty &&
            listings.first.latitude != null &&
            listings.first.longitude != null
        ? LatLng(listings.first.latitude!, listings.first.longitude!)
        : const LatLng(30.5085, 47.7832); // Basra coordinates

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: initialPosition,
        zoom: 12,
      ),
      markers: markers,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      mapType: MapType.normal,
      onMapCreated: (controller) {
        _mapController = controller;
      },
    ).animate().fadeIn(duration: 500.ms);
  }

  // Loading State
  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(DarYColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            'جاري تحميل العقارات...',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: DarYColors.textGrey,
            ),
          ),
        ],
      ).animate().fadeIn(),
    );
  }

  // Error State
  Widget _buildErrorState(ThemeData theme, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: DarYColors.error,
          ),
          const SizedBox(height: 16),
          Text(
            'حدث خطأ',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: DarYColors.textGrey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ).animate().fadeIn(),
    );
  }

  // Empty State
  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: DarYColors.greyLight,
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(
              Icons.home_work_outlined,
              size: 64,
              color: DarYColors.grey,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'لا توجد عقارات',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'جرّب تعديل معايير البحث أو الفلتر',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: DarYColors.textGrey,
            ),
          ),
        ],
      ).animate().fadeIn().scale(),
    );
  }
}

