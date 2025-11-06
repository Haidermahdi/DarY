import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../app/theme.dart';
import '../../../repositories/listings_repo.dart';
import '../../../models/listing.dart';
import '../screens/listings_screen.dart';

class ProfessionalFiltersSheet extends ConsumerStatefulWidget {
  const ProfessionalFiltersSheet({super.key});

  @override
  ConsumerState<ProfessionalFiltersSheet> createState() =>
      _ProfessionalFiltersSheetState();
}

class _ProfessionalFiltersSheetState
    extends ConsumerState<ProfessionalFiltersSheet> {
  ListingType? _selectedType;
  PropertyType? _selectedPropertyType;
  double _minPrice = 0;
  double _maxPrice = 500000000;
  int? _bedrooms;
  int? _bathrooms;
  double? _minAreaSize;
  double? _maxAreaSize;
  bool? _furnished;
  bool? _featured;
  bool? _verified;
  bool? _hasImages;
  bool? _hasVideos;
  SortOrder? _sortBy;

  @override
  void initState() {
    super.initState();
    final currentFilters = ref.read(listingsFiltersProvider);
    if (currentFilters != null) {
      _selectedType = currentFilters.type;
      _selectedPropertyType = currentFilters.propertyType;
      _minPrice = currentFilters.priceMin ?? 0;
      _maxPrice = currentFilters.priceMax ?? 500000000;
      _bedrooms = currentFilters.bedrooms;
      _bathrooms = currentFilters.bathrooms;
      _minAreaSize = currentFilters.areaSizeMin;
      _maxAreaSize = currentFilters.areaSizeMax;
      _furnished = currentFilters.furnished;
      _featured = currentFilters.featured;
      _verified = currentFilters.verified;
      _hasImages = currentFilters.hasImages;
      _hasVideos = currentFilters.hasVideos;
      _sortBy = currentFilters.sortBy;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: DarYColors.grey.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'فلترة العقارات',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.clear_all_rounded, size: 20),
                      label: const Text('مسح الكل'),
                      style: TextButton.styleFrom(
                        foregroundColor: DarYColors.error,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 200.ms).slideX(begin: -0.1, end: 0),

              const Divider(height: 24),

              // Filters Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    // Listing Type
                    _buildSection(
                      'نوع الإعلان',
                      _buildTypeSelector(),
                      theme,
                    ),

                    const SizedBox(height: 24),

                    // Property Type
                    _buildSection(
                      'نوع العقار',
                      _buildPropertyTypeSelector(),
                      theme,
                    ),

                    const SizedBox(height: 24),

                    // Price Range
                    _buildSection(
                      'السعر',
                      _buildPriceRangeSlider(),
                      theme,
                    ),

                    const SizedBox(height: 24),

                    // Bedrooms & Bathrooms
                    _buildSection(
                      'الغرف والحمامات',
                      _buildRoomsSelector(),
                      theme,
                    ),

                    const SizedBox(height: 24),

                    // Area Size
                    _buildSection(
                      'المساحة (م²)',
                      _buildAreaSizeInputs(),
                      theme,
                    ),

                    const SizedBox(height: 24),

                    // Additional Filters
                    _buildSection(
                      'فلاتر إضافية',
                      _buildAdditionalFilters(),
                      theme,
                    ),

                    const SizedBox(height: 24),

                    // Sort By
                    _buildSection(
                      'الترتيب حسب',
                      _buildSortBySelector(),
                      theme,
                    ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),

              // Apply Button
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_rounded),
                        const SizedBox(width: 8),
                        Text('تطبيق الفلتر',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, Widget child, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: DarYColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildChoiceChip(
            label: 'للبيع',
            isSelected: _selectedType == ListingType.sale,
            onSelected: () {
              setState(() {
                _selectedType = _selectedType == ListingType.sale
                    ? null
                    : ListingType.sale;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildChoiceChip(
            label: 'للإيجار',
            isSelected: _selectedType == ListingType.rent,
            onSelected: () {
              setState(() {
                _selectedType = _selectedType == ListingType.rent
                    ? null
                    : ListingType.rent;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyTypeSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: PropertyType.values.map((type) {
        return _buildChoiceChip(
          label: type.displayName,
          isSelected: _selectedPropertyType == type,
          onSelected: () {
            setState(() {
              _selectedPropertyType =
                  _selectedPropertyType == type ? null : type;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? DarYColors.primary
                : DarYColors.greyLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? DarYColors.primary
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : DarYColors.textDark,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRangeSlider() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_formatPrice(_minPrice)} د.ع',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: DarYColors.primary,
              ),
            ),
            const Text('إلى'),
            Text(
              '${_formatPrice(_maxPrice)} د.ع',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: DarYColors.primary,
              ),
            ),
          ],
        ),
        RangeSlider(
          values: RangeValues(_minPrice, _maxPrice),
          min: 0,
          max: 500000000,
          divisions: 100,
          activeColor: DarYColors.primary,
          inactiveColor: DarYColors.greyLight,
          onChanged: (values) {
            setState(() {
              _minPrice = values.start;
              _maxPrice = values.end;
            });
          },
        ),
      ],
    );
  }

  Widget _buildRoomsSelector() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('غرف النوم'),
                  const SizedBox(height: 8),
                  _buildNumberSelector(
                    value: _bedrooms,
                    onChanged: (value) {
                      setState(() {
                        _bedrooms = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الحمامات'),
                  const SizedBox(height: 8),
                  _buildNumberSelector(
                    value: _bathrooms,
                    onChanged: (value) {
                      setState(() {
                        _bathrooms = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNumberSelector({
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    return Row(
      children: List.generate(6, (index) {
        final num = index == 5 ? null : index + 1;
        final label = index == 5 ? 'أي' : '${index + 1}';
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              onTap: () => onChanged(num),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: value == num
                      ? DarYColors.primary
                      : DarYColors.greyLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: value == num ? Colors.white : DarYColors.textDark,
                      fontWeight: value == num ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildAreaSizeInputs() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'من',
              suffixText: 'م²',
            ),
            onChanged: (value) {
              setState(() {
                _minAreaSize = double.tryParse(value);
              });
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'إلى',
              suffixText: 'م²',
            ),
            onChanged: (value) {
              setState(() {
                _maxAreaSize = double.tryParse(value);
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalFilters() {
    return Column(
      children: [
        _buildCheckboxTile(
          'مفروش',
          _furnished ?? false,
          (value) {
            setState(() {
              _furnished = value ? true : null;
            });
          },
        ),
        _buildCheckboxTile(
          'مميز',
          _featured ?? false,
          (value) {
            setState(() {
              _featured = value ? true : null;
            });
          },
        ),
        _buildCheckboxTile(
          'موثق',
          _verified ?? false,
          (value) {
            setState(() {
              _verified = value ? true : null;
            });
          },
        ),
        _buildCheckboxTile(
          'يحتوي على صور',
          _hasImages ?? false,
          (value) {
            setState(() {
              _hasImages = value ? true : null;
            });
          },
        ),
        _buildCheckboxTile(
          'يحتوي على فيديو',
          _hasVideos ?? false,
          (value) {
            setState(() {
              _hasVideos = value ? true : null;
            });
          },
        ),
      ],
    );
  }

  Widget _buildCheckboxTile(
      String title, bool value, ValueChanged<bool> onChanged) {
    return CheckboxListTile(
      title: Text(title),
      value: value,
      activeColor: DarYColors.primary,
      onChanged: (val) => onChanged(val ?? false),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildSortBySelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildChoiceChip(
          label: 'الأحدث',
          isSelected: _sortBy == SortOrder.newest,
          onSelected: () {
            setState(() {
              _sortBy = _sortBy == SortOrder.newest ? null : SortOrder.newest;
            });
          },
        ),
        _buildChoiceChip(
          label: 'السعر (منخفض → عالي)',
          isSelected: _sortBy == SortOrder.priceLowToHigh,
          onSelected: () {
            setState(() {
              _sortBy = _sortBy == SortOrder.priceLowToHigh
                  ? null
                  : SortOrder.priceLowToHigh;
            });
          },
        ),
        _buildChoiceChip(
          label: 'السعر (عالي → منخفض)',
          isSelected: _sortBy == SortOrder.priceHighToLow,
          onSelected: () {
            setState(() {
              _sortBy = _sortBy == SortOrder.priceHighToLow
                  ? null
                  : SortOrder.priceHighToLow;
            });
          },
        ),
        _buildChoiceChip(
          label: 'الأكثر مشاهدة',
          isSelected: _sortBy == SortOrder.mostViewed,
          onSelected: () {
            setState(() {
              _sortBy =
                  _sortBy == SortOrder.mostViewed ? null : SortOrder.mostViewed;
            });
          },
        ),
      ],
    );
  }

  void _applyFilters() {
    final filters = ListingsFilters(
      type: _selectedType,
      propertyType: _selectedPropertyType,
      priceMin: _minPrice > 0 ? _minPrice : null,
      priceMax: _maxPrice < 500000000 ? _maxPrice : null,
      bedrooms: _bedrooms,
      bathrooms: _bathrooms,
      areaSizeMin: _minAreaSize,
      areaSizeMax: _maxAreaSize,
      furnished: _furnished,
      featured: _featured,
      verified: _verified,
      hasImages: _hasImages,
      hasVideos: _hasVideos,
      sortBy: _sortBy,
    );

    ref.read(listingsFiltersProvider.notifier).state = filters;
    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _selectedType = null;
      _selectedPropertyType = null;
      _minPrice = 0;
      _maxPrice = 500000000;
      _bedrooms = null;
      _bathrooms = null;
      _minAreaSize = null;
      _maxAreaSize = null;
      _furnished = null;
      _featured = null;
      _verified = null;
      _hasImages = null;
      _hasVideos = null;
      _sortBy = null;
    });
    ref.read(listingsFiltersProvider.notifier).state = null;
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

