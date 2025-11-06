import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../repositories/listings_repo.dart';
import '../../../models/listing.dart';
import '../screens/listings_screen.dart'; // Import for listingsFiltersProvider

class EnhancedFiltersSheet extends ConsumerStatefulWidget {
  const EnhancedFiltersSheet({super.key});

  @override
  ConsumerState<EnhancedFiltersSheet> createState() => _EnhancedFiltersSheetState();
}

class _EnhancedFiltersSheetState extends ConsumerState<EnhancedFiltersSheet> {
  // Filter state
  ListingType? _selectedType;
  PropertyType? _selectedPropertyType;
  RangeValues? _priceRange;
  RangeValues? _areaRange;
  int? _bedrooms;
  int? _bathrooms;
  bool? _furnished;
  bool? _featured;
  bool? _verified;
  bool? _hasImages;
  SortOrder? _sortBy;

  @override
  void initState() {
    super.initState();
    _loadCurrentFilters();
  }

  void _loadCurrentFilters() {
    final filters = ref.read(listingsFiltersProvider);
    if (filters != null) {
      setState(() {
        _selectedType = filters.type;
        _selectedPropertyType = filters.propertyType;
        _priceRange = filters.priceMin != null && filters.priceMax != null
            ? RangeValues(filters.priceMin!, filters.priceMax!)
            : null;
        _areaRange = filters.areaSizeMin != null && filters.areaSizeMax != null
            ? RangeValues(filters.areaSizeMin!, filters.areaSizeMax!)
            : null;
        _bedrooms = filters.bedrooms;
        _bathrooms = filters.bathrooms;
        _furnished = filters.furnished;
        _featured = filters.featured;
        _verified = filters.verified;
        _hasImages = filters.hasImages;
        _sortBy = filters.sortBy;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الفلاتر',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('مسح الكل'),
                ),
              ],
            ),
          ),
          
          // Filters content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type filter
                  _buildSectionTitle('النوع'),
                  _buildTypeFilter(),
                  
                  const SizedBox(height: 24),
                  
                  // Property Type
                  _buildSectionTitle('نوع العقار'),
                  _buildPropertyTypeFilter(),
                  
                  const SizedBox(height: 24),
                  
                  // Price range
                  _buildSectionTitle('السعر (دينار)'),
                  _buildPriceRange(),
                  
                  const SizedBox(height: 24),
                  
                  // Area range
                  _buildSectionTitle('المساحة (م²)'),
                  _buildAreaRange(),
                  
                  const SizedBox(height: 24),
                  
                  // Bedrooms & Bathrooms
                  _buildSectionTitle('المواصفات'),
                  _buildBedroomsBathrooms(),
                  
                  const SizedBox(height: 24),
                  
                  // Features
                  _buildSectionTitle('المميزات'),
                  _buildFeaturesFilter(),
                  
                  const SizedBox(height: 24),
                  
                  // Sort
                  _buildSectionTitle('الترتيب'),
                  _buildSortFilter(),
                ],
              ),
            ),
          ),
          
          // Apply button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 6,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('تطبيق الفلاتر', style: TextStyle(fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTypeFilter() {
    return Row(
      children: [
        Expanded(
          child: _buildFilterChip(
            label: 'إيجار',
            selected: _selectedType == ListingType.rent,
            onTap: () {
              setState(() {
                _selectedType = _selectedType == ListingType.rent
                    ? null
                    : ListingType.rent;
              });
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterChip(
            label: 'بيع',
            selected: _selectedType == ListingType.sale,
            onTap: () {
              setState(() {
                _selectedType = _selectedType == ListingType.sale
                    ? null
                    : ListingType.sale;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyTypeFilter() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: PropertyType.values.map((type) {
        return _buildFilterChip(
          label: type.displayName,
          selected: _selectedPropertyType == type,
          onTap: () {
            setState(() {
              _selectedPropertyType = _selectedPropertyType == type
                  ? null
                  : type;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildPriceRange() {
    return RangeSlider(
      values: _priceRange ?? const RangeValues(0, 5000000000),
      min: 0,
      max: 5000000000,
      divisions: 50,
      labels: RangeLabels(
        _formatPrice(_priceRange?.start ?? 0),
        _formatPrice(_priceRange?.end ?? 5000000000),
      ),
      onChanged: (values) {
        setState(() {
          _priceRange = values;
        });
      },
    );
  }

  Widget _buildAreaRange() {
    return RangeSlider(
      values: _areaRange ?? const RangeValues(0, 1000),
      min: 0,
      max: 1000,
      divisions: 50,
      labels: RangeLabels(
        '${_areaRange?.start.toStringAsFixed(0) ?? 0}م²',
        '${_areaRange?.end.toStringAsFixed(0) ?? 1000}م²',
      ),
      onChanged: (values) {
        setState(() {
          _areaRange = values;
        });
      },
    );
  }

  Widget _buildBedroomsBathrooms() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int?>(
            decoration: const InputDecoration(
              labelText: 'عدد الغرف',
              border: OutlineInputBorder(),
            ),
            initialValue: _bedrooms,
            items: [
              const DropdownMenuItem(value: null, child: Text('الكل')),
              ...List.generate(6, (i) => i + 1).map(
                (i) => DropdownMenuItem(value: i, child: Text('$i')),
              ),
            ],
            onChanged: (value) => setState(() => _bedrooms = value),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DropdownButtonFormField<int?>(
            decoration: const InputDecoration(
              labelText: 'عدد الحمامات',
              border: OutlineInputBorder(),
            ),
            initialValue: _bathrooms,
            items: [
              const DropdownMenuItem(value: null, child: Text('الكل')),
              ...List.generate(5, (i) => i + 1).map(
                (i) => DropdownMenuItem(value: i, child: Text('$i')),
              ),
            ],
            onChanged: (value) => setState(() => _bathrooms = value),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesFilter() {
    return Column(
      children: [
        CheckboxListTile(
          title: const Text('مفروش'),
          value: _furnished ?? false,
          onChanged: (value) => setState(() => _furnished = value),
        ),
        CheckboxListTile(
          title: const Text('مميز'),
          value: _featured ?? false,
          onChanged: (value) => setState(() => _featured = value),
        ),
        CheckboxListTile(
          title: const Text('موثق'),
          value: _verified ?? false,
          onChanged: (value) => setState(() => _verified = value),
        ),
        CheckboxListTile(
          title: const Text('يحتوي على صور'),
          value: _hasImages ?? false,
          onChanged: (value) => setState(() => _hasImages = value),
        ),
      ],
    );
  }

  Widget _buildSortFilter() {
    return Column(
      children: SortOrder.values.map((order) {
        return RadioListTile<SortOrder>(
          title: Text(_getSortLabel(order)),
          value: order,
          groupValue: _sortBy,
          onChanged: (value) => setState(() => _sortBy = value),
        );
      }).toList(),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)}M';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)}K';
    }
    return price.toStringAsFixed(0);
  }

  String _getSortLabel(SortOrder order) {
    switch (order) {
      case SortOrder.newest:
        return 'الأحدث';
      case SortOrder.oldest:
        return 'الأقدم';
      case SortOrder.priceLowToHigh:
        return 'السعر: من الأقل للأعلى';
      case SortOrder.priceHighToLow:
        return 'السعر: من الأعلى للأقل';
      case SortOrder.nearest:
        return 'الأقرب';
      case SortOrder.mostViewed:
        return 'الأكثر مشاهدة';
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedType = null;
      _selectedPropertyType = null;
      _priceRange = null;
      _areaRange = null;
      _bedrooms = null;
      _bathrooms = null;
      _furnished = null;
      _featured = null;
      _verified = null;
      _hasImages = null;
      _sortBy = null;
    });
    ref.read(listingsFiltersProvider.notifier).state = null;
    Navigator.pop(context);
  }

  void _applyFilters() {
    final filters = ListingsFilters(
      type: _selectedType,
      propertyType: _selectedPropertyType,
      priceMin: _priceRange?.start,
      priceMax: _priceRange?.end,
      areaSizeMin: _areaRange?.start,
      areaSizeMax: _areaRange?.end,
      bedrooms: _bedrooms,
      bathrooms: _bathrooms,
      furnished: _furnished,
      featured: _featured,
      verified: _verified,
      hasImages: _hasImages,
      sortBy: _sortBy,
    );

    ref.read(listingsFiltersProvider.notifier).state = filters;
    Navigator.pop(context);
  }
}

