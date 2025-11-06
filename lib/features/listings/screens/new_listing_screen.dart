import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../models/listing.dart';
import '../../../repositories/listings_repo.dart';
import '../../../repositories/auth_repo.dart';
import '../../common/app_button.dart';
import '../../common/app_text_field.dart';

class NewListingScreen extends ConsumerStatefulWidget {
  const NewListingScreen({super.key});

  @override
  ConsumerState<NewListingScreen> createState() => _NewListingScreenState();
}

class _NewListingScreenState extends ConsumerState<NewListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _titleEnController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _areaController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _areaSizeController = TextEditingController();
  final _buildYearController = TextEditingController();
  final _amenityController = TextEditingController();

  ListingType? _selectedType;
  PropertyType? _selectedPropertyType;
  bool _furnished = false;
  bool _hasParking = false;
  bool _hasAC = false;
  bool _hasGarden = false;
  bool _hasPool = false;
  bool _hasSecurity = false;
  bool _hasElevator = false;
  List<File> _selectedImages = [];
  List<String> _amenities = [];
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _titleEnController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _areaSizeController.dispose();
    _buildYearController.dispose();
    _amenityController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final images = await _picker.pickMultiImage();
    if (images != null) {
      setState(() {
        _selectedImages.addAll(images.map((file) => File(file.path)));
      });
    }
  }

  void _addAmenity() {
    final amenity = _amenityController.text.trim();
    if (amenity.isNotEmpty && !_amenities.contains(amenity)) {
      setState(() {
        _amenities.add(amenity);
        _amenityController.clear();
      });
    }
  }

  void _removeAmenity(String amenity) {
    setState(() {
      _amenities.remove(amenity);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedType == null || _selectedPropertyType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تحديد نوع العقار')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepoProvider);
      if (authRepo == null) {
        throw Exception('يجب تسجيل الدخول');
      }

      final listingsRepo = ref.read(listingsRepoProvider);

      final listing = Listing(
        id: const Uuid().v4(),
        ownerId: authRepo.id,
        type: _selectedType!,
        propertyType: _selectedPropertyType!,
        title: _titleController.text.trim(),
        titleEn: _titleEnController.text.trim().isEmpty
            ? null
            : _titleEnController.text.trim(),
        description: _descriptionController.text.trim(),
        city: _cityController.text.trim(),
        area: _areaController.text.trim().isEmpty
            ? null
            : _areaController.text.trim(),
        locationText: _locationController.text.trim().isEmpty
            ? null
            : _locationController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        bedrooms: _bedroomsController.text.trim().isEmpty
            ? null
            : int.tryParse(_bedroomsController.text.trim()),
        bathrooms: _bathroomsController.text.trim().isEmpty
            ? null
            : int.tryParse(_bathroomsController.text.trim()),
        areaSize: _areaSizeController.text.trim().isEmpty
            ? null
            : double.tryParse(_areaSizeController.text.trim()),
        buildYear: _buildYearController.text.trim().isEmpty
            ? null
            : _buildYearController.text.trim(),
        furnished: _furnished,
        hasParking: _hasParking,
        hasAC: _hasAC,
        hasGarden: _hasGarden,
        hasPool: _hasPool,
        hasSecurity: _hasSecurity,
        hasElevator: _hasElevator,
        amenities: _amenities,
        images: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await listingsRepo.create(listing, images: _selectedImages);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة العقار بنجاح!'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة عقار جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // نوع الإعلان
              DropdownButtonFormField<ListingType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'نوع الإعلان *',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: ListingType.rent, child: Text('للإيجار')),
                  DropdownMenuItem(value: ListingType.sale, child: Text('للبيع')),
                ],
                onChanged: (value) => setState(() => _selectedType = value),
                validator: (value) => value == null ? 'يرجى اختيار نوع الإعلان' : null,
              ),
              const SizedBox(height: 16),
              
              // نوع العقار
              DropdownButtonFormField<PropertyType>(
                value: _selectedPropertyType,
                decoration: const InputDecoration(
                  labelText: 'نوع العقار *',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: PropertyType.apartment, child: Text('شقة')),
                  DropdownMenuItem(value: PropertyType.house, child: Text('بيت')),
                  DropdownMenuItem(value: PropertyType.villa, child: Text('فيلا')),
                  DropdownMenuItem(value: PropertyType.land, child: Text('أرض')),
                  DropdownMenuItem(value: PropertyType.shop, child: Text('محل')),
                  DropdownMenuItem(value: PropertyType.commercial, child: Text('تجاري')),
                  DropdownMenuItem(value: PropertyType.farm, child: Text('مزرعة')),
                  DropdownMenuItem(value: PropertyType.investment, child: Text('استثمار')),
                ],
                onChanged: (value) => setState(() => _selectedPropertyType = value),
                validator: (value) => value == null ? 'يرجى اختيار نوع العقار' : null,
              ),
              const SizedBox(height: 24),

              // العنوان
              AppTextField(
                label: 'العنوان (عربي) *',
                controller: _titleController,
                validator: (value) => value?.isEmpty ?? true ? 'يرجى إدخال العنوان' : null,
              ),
              const SizedBox(height: 16),

              // العنوان بالإنجليزي
              AppTextField(
                label: 'العنوان (إنجليزي)',
                controller: _titleEnController,
              ),
              const SizedBox(height: 16),

              // الوصف
              AppTextField(
                label: 'الوصف *',
                controller: _descriptionController,
                maxLines: 5,
                validator: (value) => value?.isEmpty ?? true ? 'يرجى إدخال الوصف' : null,
              ),
              const SizedBox(height: 24),

              // الموقع
              AppTextField(
                label: 'المدينة *',
                controller: _cityController,
                validator: (value) => value?.isEmpty ?? true ? 'يرجى إدخال المدينة' : null,
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'المنطقة',
                controller: _areaController,
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'العنوان التفصيلي',
                controller: _locationController,
                hint: 'مثال: شارع الجامعة، حي الأطباء',
              ),
              const SizedBox(height: 24),

              // السعر
              AppTextField(
                label: 'السعر (دينار عراقي) *',
                controller: _priceController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'يرجى إدخال السعر';
                  if (double.tryParse(value!) == null) return 'يرجى إدخال رقم صحيح';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // المواصفات
              Text(
                'المواصفات',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'عدد الغرف',
                      controller: _bedroomsController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'عدد الحمامات',
                      controller: _bathroomsController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'المساحة (م²)',
                controller: _areaSizeController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              AppTextField(
                label: 'سنة البناء',
                controller: _buildYearController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // المميزات (Checkboxes)
              CheckboxListTile(
                title: const Text('مفروش'),
                value: _furnished,
                onChanged: (value) => setState(() => _furnished = value ?? false),
              ),
              CheckboxListTile(
                title: const Text('موقف سيارات'),
                value: _hasParking,
                onChanged: (value) => setState(() => _hasParking = value ?? false),
              ),
              CheckboxListTile(
                title: const Text('تكييف'),
                value: _hasAC,
                onChanged: (value) => setState(() => _hasAC = value ?? false),
              ),
              CheckboxListTile(
                title: const Text('حديقة'),
                value: _hasGarden,
                onChanged: (value) => setState(() => _hasGarden = value ?? false),
              ),
              CheckboxListTile(
                title: const Text('مسبح'),
                value: _hasPool,
                onChanged: (value) => setState(() => _hasPool = value ?? false),
              ),
              CheckboxListTile(
                title: const Text('أمن'),
                value: _hasSecurity,
                onChanged: (value) => setState(() => _hasSecurity = value ?? false),
              ),
              CheckboxListTile(
                title: const Text('مصعد'),
                value: _hasElevator,
                onChanged: (value) => setState(() => _hasElevator = value ?? false),
              ),
              const SizedBox(height: 16),

              // المميزات الإضافية
              Text(
                'مميزات إضافية',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amenityController,
                      decoration: const InputDecoration(
                        hintText: 'أضف ميزة (مثال: مطبخ حديث)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addAmenity,
                    color: Theme.of(context).primaryColor,
                  ),
                ],
              ),
              if (_amenities.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _amenities.map((amenity) {
                    return Chip(
                      label: Text(amenity),
                      onDeleted: () => _removeAmenity(amenity),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),

              // الصور
              Text(
                'الصور',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('إضافة صور'),
              ),
              const SizedBox(height: 8),
              if (_selectedImages.isNotEmpty)
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _selectedImages[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: IconButton(
                                icon: const Icon(Icons.close, color: Colors.white),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding: const EdgeInsets.all(4),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedImages.removeAt(index);
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 32),

              // زر الإرسال
              AppButton(
                text: 'إضافة العقار',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

