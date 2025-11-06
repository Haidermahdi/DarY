import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/enhanced_listing_card.dart';
import '../widgets/enhanced_filters_sheet.dart';
import '../../../repositories/listings_repo.dart';
import '../../../models/listing.dart';
import '../../common/empty_state.dart';
import 'listings_screen.dart'; // Import for listingsFiltersProvider

enum ViewMode { list, map }

final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.list);
final searchQueryProvider = StateProvider<String>((ref) => '');

class EnhancedListingsScreen extends ConsumerStatefulWidget {
  const EnhancedListingsScreen({super.key});

  @override
  ConsumerState<EnhancedListingsScreen> createState() => _EnhancedListingsScreenState();
}

class _EnhancedListingsScreenState extends ConsumerState<EnhancedListingsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewMode = ref.watch(viewModeProvider);
    final filters = ref.watch(listingsFiltersProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final listingsRepo = ref.watch(listingsRepoProvider);
    
    // Apply search filter
    final effectiveFilters = filters?.copyWith(
      searchQuery: searchQuery.isEmpty ? null : searchQuery,
    ) ?? (searchQuery.isEmpty ? null : ListingsFilters(searchQuery: searchQuery));
    
    final listingsStream = listingsRepo.fetch(filters: effectiveFilters);

    return Scaffold(
      body: Column(
        children: [
          // Enhanced Search Bar
          _buildSearchBar(),
          
          // View Mode Toggle
          _buildViewModeToggle(),
          
          // Listings Content
          Expanded(
            child: StreamBuilder<List<Listing>>(
              stream: listingsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('خطأ: ${snapshot.error}'));
                }

                final listings = snapshot.data ?? [];

                if (listings.isEmpty) {
                  return const EmptyState(
                    message: 'لا توجد عقارات متاحة',
                    icon: Icons.home_outlined,
                  );
                }

                if (viewMode == ViewMode.map) {
                  return _buildMapView(listings);
                }

                return _buildListView(listings);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'ابحث عن عقار...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(searchQueryProvider.notifier).state = '';
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                onChanged: (value) {
                  ref.read(searchQueryProvider.notifier).state = value;
                },
              ),
            ),
            const SizedBox(width: 8),
            // Location Button
            IconButton.filled(
              onPressed: () {
                // TODO: Implement location picker
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('قريباً: اختيار الموقع')),
                );
              },
              icon: const Icon(Icons.my_location),
              tooltip: 'تحديد موقع',
            ),
            const SizedBox(width: 8),
            // Filter Button
            IconButton.filled(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const EnhancedFiltersSheet(),
              ),
              icon: const Icon(Icons.tune),
              tooltip: 'الفلاتر',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewModeToggle() {
    final viewMode = ref.watch(viewModeProvider);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(
            icon: Icons.list,
            label: 'قائمة',
            isSelected: viewMode == ViewMode.list,
            onTap: () => ref.read(viewModeProvider.notifier).state = ViewMode.list,
          ),
          _buildToggleButton(
            icon: Icons.map,
            label: 'خريطة',
            isSelected: viewMode == ViewMode.map,
            onTap: () => ref.read(viewModeProvider.notifier).state = ViewMode.map,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: isSelected ? Colors.blue : Colors.grey),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.blue : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListView(List<Listing> listings) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      physics: const ClampingScrollPhysics(), // Faster scrolling
      cacheExtent: 500, // Cache more for smoother scrolling
      itemCount: listings.length,
      itemBuilder: (context, index) {
        return RepaintBoundary(
          key: ValueKey('listing_${listings[index].id}'),
          child: EnhancedListingCard(
            listing: listings[index],
            onTap: () => context.push('/listing/${listings[index].id}'),
          ),
        );
      },
    );
  }

  Widget _buildMapView(List<Listing> listings) {
    // TODO: Implement Google Maps view
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('عرض الخريطة قريباً'),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => ref.read(viewModeProvider.notifier).state = ViewMode.list,
            child: const Text('العودة للقائمة'),
          ),
        ],
      ),
    );
  }
}

