import 'package:flutter/material.dart';
import 'dart:ui';
import '../../app/advanced_theme.dart';
import '../../models/listing.dart';

/// 🔍 Advanced Filter Sheet
/// Professional filter interface with Glassmorphism

class AdvancedFilterSheet extends StatefulWidget {
  final PropertyFilters initialFilters;
  final Function(PropertyFilters) onApply;

  const AdvancedFilterSheet({
    super.key,
    required this.initialFilters,
    required this.onApply,
  });

  @override
  State<AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<AdvancedFilterSheet> {
  late PropertyFilters _filters;

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters.copyWith();
  }

  void _resetFilters() {
    setState(() {
      _filters = PropertyFilters();
    });
  }

  void _applyFilters() {
    widget.onApply(_filters);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 6,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          _buildHeader(),

          // Filters content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DarYSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPropertyTypeFilter(),
                  const SizedBox(height: DarYSpacing.xl),
                  _buildStatusFilter(),
                  const SizedBox(height: DarYSpacing.xl),
                  _buildPriceRangeFilter(),
                  const SizedBox(height: DarYSpacing.xl),
                  _buildAreaFilter(),
                  const SizedBox(height: DarYSpacing.xl),
                  _buildBedroomsFilter(),
                  const SizedBox(height: DarYSpacing.xl),
                  _buildBathroomsFilter(),
                  const SizedBox(height: DarYSpacing.xl),
                  _buildSortFilter(),
                ],
              ),
            ),
          ),

          // Actions
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(DarYSpacing.lg),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.primary.withOpacity(0.05),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DarYAdvancedColors.primary,
              borderRadius: BorderRadius.circular(DarYRadius.md),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: DarYSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فلترة متقدمة',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: DarYAdvancedColors.textDark,
                  ),
                ),
                Text(
                  'ابحث عن عقارك المثالي',
                  style: TextStyle(
                    fontSize: 14,
                    color: DarYAdvancedColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'نوع العقار',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textDark,
          ),
        ),
        const SizedBox(height: DarYSpacing.md),
        Wrap(
          spacing: DarYSpacing.sm,
          runSpacing: DarYSpacing.sm,
          children: PropertyType.values.map((type) {
            final isSelected = _filters.propertyType == type;
            return FilterChip(
              selected: isSelected,
              label: Text(_getPropertyTypeLabel(type)),
              onSelected: (selected) {
                setState(() {
                  _filters.propertyType = selected ? type : null;
                });
              },
              selectedColor: DarYAdvancedColors.primary.withOpacity(0.2),
              checkmarkColor: DarYAdvancedColors.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? DarYAdvancedColors.primary
                    : DarYAdvancedColors.textDark,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الحالة',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textDark,
          ),
        ),
        const SizedBox(height: DarYSpacing.md),
        Wrap(
          spacing: DarYSpacing.sm,
          runSpacing: DarYSpacing.sm,
          children: [
            _buildStatusChip('للبيع', 'sale'),
            _buildStatusChip('للإيجار', 'rent'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(String label, String value) {
    final isSelected = _filters.status == value;
    return FilterChip(
      selected: isSelected,
      label: Text(label),
      onSelected: (selected) {
        setState(() {
          _filters.status = selected ? value : null;
        });
      },
      selectedColor: DarYAdvancedColors.primary.withOpacity(0.2),
      checkmarkColor: DarYAdvancedColors.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? DarYAdvancedColors.primary
            : DarYAdvancedColors.textDark,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildPriceRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'السعر (مليون دينار)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: DarYAdvancedColors.textDark,
              ),
            ),
            Text(
              '${_filters.minPrice?.toStringAsFixed(0) ?? '0'} - ${_filters.maxPrice?.toStringAsFixed(0) ?? '500'}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: DarYAdvancedColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: DarYSpacing.md),
        RangeSlider(
          values: RangeValues(
            _filters.minPrice ?? 0,
            _filters.maxPrice ?? 500,
          ),
          min: 0,
          max: 500,
          divisions: 50,
          activeColor: DarYAdvancedColors.primary,
          inactiveColor: DarYAdvancedColors.greyLight,
          labels: RangeLabels(
            '${_filters.minPrice?.toStringAsFixed(0) ?? '0'}م',
            '${_filters.maxPrice?.toStringAsFixed(0) ?? '500'}م',
          ),
          onChanged: (values) {
            setState(() {
              _filters.minPrice = values.start;
              _filters.maxPrice = values.end;
            });
          },
        ),
      ],
    );
  }

  Widget _buildAreaFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'المساحة (م²)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: DarYAdvancedColors.textDark,
              ),
            ),
            Text(
              '${_filters.minArea?.toStringAsFixed(0) ?? '0'} - ${_filters.maxArea?.toStringAsFixed(0) ?? '1000'}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: DarYAdvancedColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: DarYSpacing.md),
        RangeSlider(
          values: RangeValues(
            _filters.minArea ?? 0,
            _filters.maxArea ?? 1000,
          ),
          min: 0,
          max: 1000,
          divisions: 100,
          activeColor: DarYAdvancedColors.primary,
          inactiveColor: DarYAdvancedColors.greyLight,
          labels: RangeLabels(
            '${_filters.minArea?.toStringAsFixed(0) ?? '0'}',
            '${_filters.maxArea?.toStringAsFixed(0) ?? '1000'}',
          ),
          onChanged: (values) {
            setState(() {
              _filters.minArea = values.start;
              _filters.maxArea = values.end;
            });
          },
        ),
      ],
    );
  }

  Widget _buildBedroomsFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'عدد غرف النوم',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textDark,
          ),
        ),
        const SizedBox(height: DarYSpacing.md),
        Wrap(
          spacing: DarYSpacing.sm,
          runSpacing: DarYSpacing.sm,
          children: [0, 1, 2, 3, 4, 5, 6].map((count) {
            final isSelected = _filters.bedrooms == count;
            final label = count == 0 ? 'استديو' : '$count غرف';
            return FilterChip(
              selected: isSelected,
              label: Text(label),
              onSelected: (selected) {
                setState(() {
                  _filters.bedrooms = selected ? count : null;
                });
              },
              selectedColor: DarYAdvancedColors.primary.withOpacity(0.2),
              checkmarkColor: DarYAdvancedColors.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? DarYAdvancedColors.primary
                    : DarYAdvancedColors.textDark,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBathroomsFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'عدد الحمامات',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textDark,
          ),
        ),
        const SizedBox(height: DarYSpacing.md),
        Wrap(
          spacing: DarYSpacing.sm,
          runSpacing: DarYSpacing.sm,
          children: [1, 2, 3, 4, 5].map((count) {
            final isSelected = _filters.bathrooms == count;
            return FilterChip(
              selected: isSelected,
              label: Text('$count'),
              onSelected: (selected) {
                setState(() {
                  _filters.bathrooms = selected ? count : null;
                });
              },
              selectedColor: DarYAdvancedColors.primary.withOpacity(0.2),
              checkmarkColor: DarYAdvancedColors.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? DarYAdvancedColors.primary
                    : DarYAdvancedColors.textDark,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSortFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الترتيب',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textDark,
          ),
        ),
        const SizedBox(height: DarYSpacing.md),
        Wrap(
          spacing: DarYSpacing.sm,
          runSpacing: DarYSpacing.sm,
          children: [
            _buildSortChip('الأحدث', 'newest', Icons.access_time),
            _buildSortChip('الأقل سعراً', 'price_asc', Icons.arrow_upward),
            _buildSortChip('الأعلى سعراً', 'price_desc', Icons.arrow_downward),
            _buildSortChip('الأصغر مساحة', 'area_asc', Icons.compress),
            _buildSortChip('الأكبر مساحة', 'area_desc', Icons.expand),
          ],
        ),
      ],
    );
  }

  Widget _buildSortChip(String label, String value, IconData icon) {
    final isSelected = _filters.sortBy == value;
    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isSelected
              ? DarYAdvancedColors.primary
              : DarYAdvancedColors.textSecondary),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      onSelected: (selected) {
        setState(() {
          _filters.sortBy = selected ? value : null;
        });
      },
      selectedColor: DarYAdvancedColors.primary.withOpacity(0.2),
      checkmarkColor: DarYAdvancedColors.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? DarYAdvancedColors.primary
            : DarYAdvancedColors.textDark,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(DarYSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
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
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _resetFilters,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: DarYAdvancedColors.primary),
                ),
                child: const Text(
                  'إعادة تعيين',
                  style: TextStyle(
                    color: DarYAdvancedColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: DarYSpacing.md),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  backgroundColor: DarYAdvancedColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                ),
                child: const Text(
                  'تطبيق الفلاتر',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPropertyTypeLabel(PropertyType type) {
    switch (type) {
      case PropertyType.apartment:
        return 'شقة';
      case PropertyType.house:
        return 'منزل';
      case PropertyType.villa:
        return 'فيلا';
      case PropertyType.land:
        return 'أرض';
      case PropertyType.shop:
        return 'محل';
      case PropertyType.commercial:
        return 'تجاري';
      case PropertyType.farm:
        return 'مزرعة';
      case PropertyType.investment:
        return 'استثماري';
    }
  }
}

/// Property Filters Model
class PropertyFilters {
  PropertyType? propertyType;
  String? status; // 'sale' or 'rent'
  double? minPrice;
  double? maxPrice;
  double? minArea;
  double? maxArea;
  int? bedrooms;
  int? bathrooms;
  String? sortBy;

  PropertyFilters({
    this.propertyType,
    this.status,
    this.minPrice,
    this.maxPrice,
    this.minArea,
    this.maxArea,
    this.bedrooms,
    this.bathrooms,
    this.sortBy,
  });

  PropertyFilters copyWith({
    PropertyType? propertyType,
    String? status,
    double? minPrice,
    double? maxPrice,
    double? minArea,
    double? maxArea,
    int? bedrooms,
    int? bathrooms,
    String? sortBy,
  }) {
    return PropertyFilters(
      propertyType: propertyType ?? this.propertyType,
      status: status ?? this.status,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minArea: minArea ?? this.minArea,
      maxArea: maxArea ?? this.maxArea,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  bool get hasFilters =>
      propertyType != null ||
      status != null ||
      minPrice != null ||
      maxPrice != null ||
      minArea != null ||
      maxArea != null ||
      bedrooms != null ||
      bathrooms != null ||
      sortBy != null;
}

