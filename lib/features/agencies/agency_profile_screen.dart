import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../l10n/app_localizations.dart';
import '../../app/advanced_theme.dart';
import '../../models/agency.dart';
import '../../models/listing.dart';
import '../../services/agency_service.dart';
import '../../data/property_repository.dart';
import '../../widgets/world_class_property_card.dart';
import 'widgets/agency_header.dart';
import 'widgets/branch_tile.dart';

/// 🏢 Agency Profile Screen
/// Displays agency/agent profile with branches and listings
class AgencyProfileScreen extends StatefulWidget {
  final String agencyId;

  const AgencyProfileScreen({
    super.key,
    required this.agencyId,
  });

  @override
  State<AgencyProfileScreen> createState() => _AgencyProfileScreenState();
}

class _AgencyProfileScreenState extends State<AgencyProfileScreen>
    with SingleTickerProviderStateMixin {
  final AgencyService _agencyService = AgencyService();
  final PropertyRepository _propertyRepository = PropertyRepository();

  Agency? _agency;
  List<Listing> _properties = [];
  bool _isLoadingAgency = true;
  bool _isLoadingProperties = true;

  // Filters
  ListingType? _selectedListingType;
  PropertyType? _selectedPropertyType;
  String? _selectedCity;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAgency();
    _loadProperties();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAgency() async {
    setState(() => _isLoadingAgency = true);

    try {
      final agency = await _agencyService.getAgency(widget.agencyId);
      setState(() {
        _agency = agency;
        _isLoadingAgency = false;
      });
    } catch (e) {
      debugPrint('Error loading agency: $e');
      setState(() => _isLoadingAgency = false);
    }
  }

  Future<void> _loadProperties() async {
    setState(() => _isLoadingProperties = true);

    try {
      final properties = await _propertyRepository.listByOwner(
        widget.agencyId,
        limit: 50,
        type: _selectedListingType,
        propertyType: _selectedPropertyType,
        city: _selectedCity,
      );
      setState(() {
        _properties = properties;
        _isLoadingProperties = false;
      });
    } catch (e) {
      debugPrint('Error loading properties: $e');
      setState(() => _isLoadingProperties = false);
    }
  }

  void _showPropertyFilters() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DarYRadius.xl)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(DarYSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.propertyFilters,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _selectedListingType = null;
                        _selectedPropertyType = null;
                        _selectedCity = null;
                      });
                    },
                    child: Text(l10n.reset),
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.md),

              // Listing Type
              Text(
                l10n.listingType,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DarYSpacing.sm),
              Wrap(
                spacing: DarYSpacing.sm,
                runSpacing: DarYSpacing.sm,
                children: ListingType.values.map((type) {
                  return FilterChip(
                    label: Text(type.displayName),
                    selected: _selectedListingType == type,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedListingType = selected ? type : null;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: DarYSpacing.lg),

              // Property Type
              Text(
                l10n.propertyType,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DarYSpacing.sm),
              Wrap(
                spacing: DarYSpacing.sm,
                runSpacing: DarYSpacing.sm,
                children: PropertyType.values.map((type) {
                  return FilterChip(
                    label: Text(type.displayName),
                    selected: _selectedPropertyType == type,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedPropertyType = selected ? type : null;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: DarYSpacing.lg),

              // Apply button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _loadProperties();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DarYAdvancedColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: DarYSpacing.md),
                  ),
                  child: Text(l10n.apply),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    if (_isLoadingAgency) {
      return Scaffold(
        backgroundColor: DarYAdvancedColors.background,
        appBar: AppBar(
          backgroundColor: DarYAdvancedColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_agency == null) {
      return Scaffold(
        backgroundColor: DarYAdvancedColors.background,
        appBar: AppBar(
          backgroundColor: DarYAdvancedColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 80,
                color: DarYAdvancedColors.error,
              ),
              const SizedBox(height: DarYSpacing.md),
              Text(
                l10n.agencyNotFound,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Agency Header
            SliverToBoxAdapter(
              child: AgencyHeader(agency: _agency!),
            ),
            
            // Spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: DarYSpacing.lg),
            ),
            
            // Tabs (sticky)
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyTabBarDelegate(
                TabBar(
                  controller: _tabController,
                      labelColor: DarYAdvancedColors.primary,
                      unselectedLabelColor: DarYAdvancedColors.textSecondary,
                      indicatorColor: DarYAdvancedColors.primary,
                      tabs: [
                        Tab(
                          text: '${l10n.listings} (${_properties.length})',
                        ),
                        Tab(
                          text: '${l10n.branches} (${_agency!.branches.length})',
                        ),
                      ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            // Listings tab
            _buildListingsTab(isRtl),

            // Branches tab
            _buildBranchesTab(isRtl),
          ],
        ),
      ),
    );
  }

  Widget _buildListingsTab(bool isRtl) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        // Filter button
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(DarYSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.allListings,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _showPropertyFilters,
                icon: Badge(
                  isLabelVisible: _selectedListingType != null ||
                      _selectedPropertyType != null ||
                      _selectedCity != null,
                  child: const Icon(Icons.filter_list, size: 18),
                ),
                label: Text(l10n.filter),
              ),
            ],
          ),
        ),

        // Properties list
        Expanded(
          child: _isLoadingProperties
              ? const Center(child: CircularProgressIndicator())
              : _properties.isEmpty
                  ? _buildEmptyProperties(isRtl)
                  : RefreshIndicator(
                      onRefresh: _loadProperties,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(DarYSpacing.md),
                        itemCount: _properties.length,
                        itemBuilder: (context, index) {
                          final property = _properties[index];
                          return WorldClassPropertyCard(
                            listing: property,
                            onTap: () => context.push('/listing/${property.id}'),
                          ).animate(delay: (50 * index).ms).fadeIn();
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildBranchesTab(bool isRtl) {
    final l10n = AppLocalizations.of(context)!;
    if (_agency!.branches.isEmpty) {
      return SingleChildScrollView(
        child: Container(
          height: 400,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.business_outlined,
                size: 80,
                color: DarYAdvancedColors.textTertiary,
              ),
              const SizedBox(height: DarYSpacing.md),
              Text(
                l10n.noBranches,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(DarYSpacing.md),
      itemCount: _agency!.branches.length,
      itemBuilder: (context, index) {
        final branch = _agency!.branches[index];
        return BranchTile(
          branch: branch,
          index: index,
        ).animate(delay: (50 * index).ms).fadeIn().slideY(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildEmptyProperties(bool isRtl) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.home_work_outlined,
            size: 80,
            color: DarYAdvancedColors.textTertiary,
          ),
          const SizedBox(height: DarYSpacing.md),
          Text(
            l10n.noProperties,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: DarYSpacing.sm),
          Text(
            l10n.noListingsYet,
            style: const TextStyle(
              color: DarYAdvancedColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky Tab Bar Delegate for pinned tabs
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return false;
  }
}

