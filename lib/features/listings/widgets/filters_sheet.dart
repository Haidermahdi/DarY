import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/listing.dart';
import '../../../repositories/listings_repo.dart';
import '../../common/app_button.dart';
import '../../common/app_text_field.dart';

final listingsFiltersProvider = StateProvider<ListingsFilters?>((ref) => null);

class FiltersSheet extends ConsumerStatefulWidget {
  const FiltersSheet({super.key});

  @override
  ConsumerState<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<FiltersSheet> {
  String? _selectedCity;
  String? _selectedArea;
  ListingType? _selectedType;
  PropertyType? _selectedPropertyType;
  final _priceMinController = TextEditingController();
  final _priceMaxController = TextEditingController();
  int? _selectedBedrooms;

  @override
  void dispose() {
    _priceMinController.dispose();
    _priceMaxController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final filters = ListingsFilters(
      city: _selectedCity,
      area: _selectedArea,
      type: _selectedType,
      propertyType: _selectedPropertyType,
      priceMin: _priceMinController.text.isNotEmpty
          ? double.tryParse(_priceMinController.text)
          : null,
      priceMax: _priceMaxController.text.isNotEmpty
          ? double.tryParse(_priceMaxController.text)
          : null,
      bedrooms: _selectedBedrooms,
    );

    ref.read(listingsFiltersProvider.notifier).state = filters;
    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _selectedCity = null;
      _selectedArea = null;
      _selectedType = null;
      _selectedPropertyType = null;
      _priceMinController.clear();
      _priceMaxController.clear();
      _selectedBedrooms = null;
    });
    ref.read(listingsFiltersProvider.notifier).state = null;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    double priceMin = 0;
    double priceMax = 10000000;
    
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'تصفية النتائج',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<ListingType>(
            value: _selectedType,
            decoration: const InputDecoration(
              labelText: 'النوع',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: const [
              DropdownMenuItem(
                value: ListingType.rent,
                child: Text('إيجار'),
              ),
              DropdownMenuItem(
                value: ListingType.sale,
                child: Text('بيع'),
              ),
            ],
            onChanged: (value) => setState(() => _selectedType = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<PropertyType>(
            value: _selectedPropertyType,
            decoration: const InputDecoration(
              labelText: 'نوع العقار',
              prefixIcon: Icon(Icons.home_outlined),
            ),
            items: const [
              DropdownMenuItem(
                value: PropertyType.apartment,
                child: Text('شقة'),
              ),
              DropdownMenuItem(
                value: PropertyType.house,
                child: Text('بيت'),
              ),
              DropdownMenuItem(
                value: PropertyType.land,
                child: Text('أرض'),
              ),
            ],
            onChanged: (value) => setState(() => _selectedPropertyType = value),
          ),
          const SizedBox(height: 24),
          Text(
            'نطاق السعر',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          RangeSlider(
            values: RangeValues(
              _priceMinController.text.isNotEmpty ? double.tryParse(_priceMinController.text) ?? priceMin : priceMin,
              _priceMaxController.text.isNotEmpty ? double.tryParse(_priceMaxController.text) ?? priceMax : priceMax,
            ),
            min: 0,
            max: 10000000,
            divisions: 100,
            labels: RangeLabels(
              '${_priceMinController.text.isNotEmpty ? _priceMinController.text : "0"}',
              '${_priceMaxController.text.isNotEmpty ? _priceMaxController.text : "10000000"}',
            ),
            onChanged: (values) {
              setState(() {
                _priceMinController.text = values.start.toInt().toString();
                _priceMaxController.text = values.end.toInt().toString();
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 150,
                child: AppTextField(
                  label: 'الحد الأدنى',
                  controller: _priceMinController,
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(
                width: 150,
                child: AppTextField(
                  label: 'الحد الأقصى',
                  controller: _priceMaxController,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<int>(
            value: _selectedBedrooms,
            decoration: const InputDecoration(
              labelText: 'عدد الغرف',
              prefixIcon: Icon(Icons.bed_outlined),
            ),
            items: [1, 2, 3, 4, 5, 6]
                .map((n) => DropdownMenuItem(value: n, child: Text('$n غرف')))
                .toList(),
            onChanged: (value) => setState(() => _selectedBedrooms = value),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearFilters,
                  icon: const Icon(Icons.clear),
                  label: const Text('إلغاء'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _applyFilters,
                  icon: const Icon(Icons.check),
                  label: const Text('تطبيق الفلاتر'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

