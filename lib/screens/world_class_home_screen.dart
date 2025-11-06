import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../app/advanced_theme.dart';
import '../ads/ad_slot.dart';
import '../models/listing.dart';
import '../widgets/world_class_property_card.dart';
import '../widgets/world_class_search_bar.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/empty_error_states.dart';
import '../widgets/animated_home_background.dart';
import '../features/filters/advanced_filter_sheet.dart';
import '../data/property_repository.dart';

/// 🏠 World-Class Home Screen
/// Airbnb/Bayut/Zillow-inspired interface

class WorldClassHomeScreen extends StatefulWidget {
  const WorldClassHomeScreen({super.key});

  @override
  State<WorldClassHomeScreen> createState() => _WorldClassHomeScreenState();
}

class _WorldClassHomeScreenState extends State<WorldClassHomeScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  
  double _appBarOpacity = 0.0;
  List<Listing> _listings = [];
  List<Listing> _filteredListings = [];
  bool _isLoading = true;
  PropertyFilters _filters = PropertyFilters();
  String _searchQuery = '';
  String? _selectedQuickFilter;
  Timer? _searchDebounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadListings();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _sheetController.dispose();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final newOpacity = (offset / 150).clamp(0.0, 1.0);
    
    // Only update if opacity changed significantly (reduce setState calls during scroll)
    if ((newOpacity - _appBarOpacity).abs() > 0.05) {
      setState(() {
        _appBarOpacity = newOpacity;
      });
    }
  }

  Future<void> _loadListings() async {
    setState(() => _isLoading = true);
    
    try {
      // Use PropertyRepository (Firestore primary, JSON fallback)
      final repository = PropertyRepository();
      final listings = await repository.getAllProperties();
      
      if (mounted) {
        setState(() {
          _listings = listings;
          _filteredListings = listings;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading listings: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _listings = [];
          _filteredListings = [];
        });
      }
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredListings = _listings.where((listing) {
        // Quick filter (sale/rent/featured/new)
        if (_selectedQuickFilter != null) {
          switch (_selectedQuickFilter) {
            case 'sale':
              if (listing.type != ListingType.sale) return false;
              break;
            case 'rent':
              if (listing.type != ListingType.rent) return false;
              break;
            case 'featured':
              if (listing.featured != true) return false;
              break;
            case 'new':
              final daysSinceCreation = DateTime.now().difference(listing.createdAt).inDays;
              if (daysSinceCreation > 30) return false;
              break;
          }
        }

        // Search query filter
        if (_searchQuery.isNotEmpty) {
          final query = _searchQuery.toLowerCase();
          if (!listing.title.toLowerCase().contains(query) &&
              !listing.address.toLowerCase().contains(query) &&
              !listing.description.toLowerCase().contains(query)) {
            return false;
          }
        }

        // Property type filter (from advanced filters)
        if (_filters.propertyType != null && listing.propertyType != _filters.propertyType) {
          return false;
        }

        // Status filter (sale/rent) - from advanced filters
        if (_filters.status != null) {
          if (_filters.status == 'sale' && listing.type != ListingType.sale) return false;
          if (_filters.status == 'rent' && listing.type != ListingType.rent) return false;
        }

        // Price range filter
        final price = listing.price > 0 ? listing.price : listing.rentPrice ?? 0;
        if (_filters.minPrice != null && price < _filters.minPrice!) {
          return false;
        }
        if (_filters.maxPrice != null && price > _filters.maxPrice!) {
          return false;
        }

        // Area range filter
        final listingArea = listing.areaSize ?? 0;
        if (_filters.minArea != null && listingArea < _filters.minArea!) {
          return false;
        }
        if (_filters.maxArea != null && listingArea > _filters.maxArea!) {
          return false;
        }

        // Bedrooms filter
        if (_filters.bedrooms != null && listing.bedrooms != _filters.bedrooms) {
          return false;
        }

        // Bathrooms filter
        if (_filters.bathrooms != null && listing.bathrooms != _filters.bathrooms) {
          return false;
        }

        return true;
      }).toList();

      // Apply sorting
      if (_filters.sortBy != null) {
        _filteredListings.sort((a, b) {
          switch (_filters.sortBy) {
            case 'price_asc':
              final priceA = a.price > 0 ? a.price : a.rentPrice ?? 0;
              final priceB = b.price > 0 ? b.price : b.rentPrice ?? 0;
              return priceA.compareTo(priceB);
            case 'price_desc':
              final priceA = a.price > 0 ? a.price : a.rentPrice ?? 0;
              final priceB = b.price > 0 ? b.price : b.rentPrice ?? 0;
              return priceB.compareTo(priceA);
            case 'area_asc':
              final aArea = a.areaSize ?? 0;
              final bArea = b.areaSize ?? 0;
              return aArea.compareTo(bArea);
            case 'area_desc':
              final aArea = a.areaSize ?? 0;
              final bArea = b.areaSize ?? 0;
              return bArea.compareTo(aArea);
            case 'newest':
            default:
              return b.createdAt.compareTo(a.createdAt);
          }
        });
      }
    });
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => AdvancedFilterSheet(
          initialFilters: _filters,
          onApply: (filters) {
            setState(() {
              _filters = filters;
            });
            _applyFilters();
          },
        ),
      ),
    );
  }

  void _onSearchChanged(String query) {
    _searchDebounceTimer?.cancel();
    setState(() => _searchQuery = query);
    
    // Debounce search filtering
    _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Image
        _buildBackgroundImage(),
        
        // Main Content
        Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: _buildAppBar(),
          body: _buildListView(),
        ),
        
        // Map/List Toggle Button
        Positioned(
          top: MediaQuery.of(context).padding.top + 60,
          left: DarYSpacing.md,
          child: _buildToggleButton(),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: DarYAdvancedColors.primary.withValues(alpha: _appBarOpacity),
      elevation: _appBarOpacity > 0.5 ? 2 : 0,
      title: AnimatedOpacity(
        opacity: _appBarOpacity,
        duration: const Duration(milliseconds: 200),
        child: const Text(
          'داري',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {
            // TODO: Open notifications
          },
        ),
      ],
    );
  }

  Widget _buildBackgroundImage() {
    // Dynamic animated background - no images
    return const AnimatedHomeBackground();
  }

  Widget _buildListView() {
    return CustomScrollView(
      controller: _scrollController,
      physics: const ClampingScrollPhysics(), // Faster than BouncingScrollPhysics
      cacheExtent: 500, // Cache more items for smoother scrolling
      slivers: [
        // Top Spacing
        SliverToBoxAdapter(
          child: SizedBox(
            height: MediaQuery.of(context).padding.top + 50,
          ),
        ),
        
        // Search Bar
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(DarYSpacing.md),
            child: WorldClassSearchBar(
              onTap: () => _openFilterSheet(),
              onChanged: _onSearchChanged,
            ),
          ),
        ),
        
        // Ad Slot
        const SliverToBoxAdapter(
          child: AdSlot(),
        ),
        
        // Filter Chips
        SliverToBoxAdapter(
          child: _buildFilterChips(),
        ),
        
        // Properties Grid
        if (_isLoading)
          const LoadingSkeletonList(count: 5)
        else if (_listings.isEmpty)
          SliverFillRemaining(
            child: EmptyState(
              title: AppLocalizations.of(context)!.noPropertiesAvailable,
              message: AppLocalizations.of(context)!.noPropertiesMessage,
              icon: Icons.home_work_outlined,
              actionLabel: AppLocalizations.of(context)!.reload,
              onAction: _loadListings,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final listing = _filteredListings[index];
                  return RepaintBoundary(
                    key: ValueKey('listing_${listing.id}'),
                    child: WorldClassPropertyCard(
                      listing: listing,
                      onTap: () => context.push('/listing/${listing.id}'),
                    ),
                  );
                },
                childCount: _filteredListings.length,
                addAutomaticKeepAlives: false, // Better performance
                addRepaintBoundaries: false, // Already using RepaintBoundary
              ),
            ),
          ),
        
        // Bottom Spacing
        const SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final chips = [
      {'label': 'الكل', 'icon': Icons.apps_rounded, 'value': null},
      {'label': 'للبيع', 'icon': Icons.sell_rounded, 'value': 'sale'},
      {'label': 'للإيجار', 'icon': Icons.key_rounded, 'value': 'rent'},
      {'label': 'مميز', 'icon': Icons.star_rounded, 'value': 'featured'},
      {'label': 'جديد', 'icon': Icons.new_releases_rounded, 'value': 'new'},
    ];

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: DarYSpacing.sm),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        reverse: true, // RTL
        padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
        itemCount: chips.length,
        cacheExtent: 200, // Cache for smoother horizontal scrolling
        itemBuilder: (context, index) {
          final chip = chips[index];
          final value = chip['value'] as String?;
          final isSelected = (value == null && _selectedQuickFilter == null) ||
              (_selectedQuickFilter == value);
          
          return Padding(
            padding: const EdgeInsets.only(left: DarYSpacing.sm),
            child: FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    chip['icon'] as IconData,
                    size: 16,
                    color: isSelected
                        ? Colors.white
                        : DarYAdvancedColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(chip['label'] as String),
                ],
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedQuickFilter = selected ? value : null;
                });
                _applyFilters();
              },
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              selectedColor: DarYAdvancedColors.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? Colors.white
                    : DarYAdvancedColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide.none,
              elevation: 2,
              shadowColor: Colors.black.withValues(alpha: 0.1),
            ),
          );
        },
      ),
    );
  }

  Widget _buildToggleButton() {
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(DarYRadius.full),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(DarYRadius.full),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: InkWell(
          onTap: () {
            // TODO: Add Google Maps API Key to enable map feature
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('ميزة الخريطة قريباً - يجب إضافة Google Maps API Key'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          borderRadius: BorderRadius.circular(DarYRadius.full),
          child: const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: DarYSpacing.md,
              vertical: DarYSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.map_rounded,
                  color: DarYAdvancedColors.primary,
                  size: 20,
                ),
                SizedBox(width: DarYSpacing.xs),
                Text(
                  'عرض على الخريطة (قريباً)',
                  style: TextStyle(
                    color: DarYAdvancedColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
