import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../models/listing.dart';
import '../../../repositories/listings_repo.dart';
import '../../../repositories/auth_repo.dart';
import '../../../services/storage_service.dart';
import '../../common/app_button.dart';
import '../../common/app_text_field.dart';
import '../../common/loaders.dart';

class EditListingScreen extends ConsumerStatefulWidget {
  final String listingId;

  const EditListingScreen({super.key, required this.listingId});

  @override
  ConsumerState<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends ConsumerState<EditListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _areaController = TextEditingController();
  final _priceController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _locationController = TextEditingController();

  ListingType? _selectedType;
  PropertyType? _selectedPropertyType;
  bool _furnished = false;
  List<File> _newImages = [];
  List<String> _existingImages = [];
  bool _isLoading = false;
  bool _isLoadingListing = true;
  Listing? _existingListing;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadListing();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    _priceController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadListing() async {
    try {
      final listingsRepo = ref.read(listingsRepoProvider);
      final listing = await listingsRepo.getById(widget.listingId);
      
      if (listing == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('الإعلان غير موجود')),
          );
          context.pop();
        }
        return;
      }

      setState(() {
        _existingListing = listing;
        _selectedType = listing.type;
        _selectedPropertyType = listing.propertyType;
        _titleController.text = listing.title;
        _descriptionController.text = listing.description;
        _cityController.text = listing.city;
        _areaController.text = listing.area ?? '';
        _priceController.text = listing.price.toStringAsFixed(0);
        _bedroomsController.text = listing.bedrooms?.toString() ?? '';
        _bathroomsController.text = listing.bathrooms?.toString() ?? '';
        _locationController.text = listing.locationText ?? '';
        _furnished = listing.furnished;
        _existingImages = List<String>.from(listing.images);
        _isLoadingListing = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingListing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل الإعلان: $e')),
        );
      }
    }
  }

  Future<void> _pickImages() async {
    final images = await _picker.pickMultiImage();
    if (images != null) {
      setState(() {
        _newImages.addAll(images.map((file) => File(file.path)));
      });
    }
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImages.removeAt(index);
    });
  }

  void _removeNewImage(int index) {
    setState(() {
      _newImages.removeAt(index);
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

    final authRepo = ref.read(authRepoProvider);
    final existingListing = _existingListing;
    if (authRepo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول')),
      );
      return;
    }
    
    if (existingListing == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الإعلان غير موجود')),
      );
      return;
    }

    // Check ownership
    if (existingListing.ownerId != authRepo.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ليس لديك صلاحية تعديل هذا الإعلان')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final listingsRepo = ref.read(listingsRepoProvider);
      final updatedData = <String, dynamic>{
        'type': _selectedType!.value,
        'propertyType': _selectedPropertyType!.value,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'city': _cityController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'furnished': _furnished,
      };

      // Optional fields
      if (_areaController.text.trim().isNotEmpty) {
        updatedData['area'] = _areaController.text.trim();
      }
      if (_bedroomsController.text.trim().isNotEmpty) {
        updatedData['bedrooms'] = int.parse(_bedroomsController.text.trim());
      }
      if (_bathroomsController.text.trim().isNotEmpty) {
        updatedData['bathrooms'] = int.parse(_bathroomsController.text.trim());
      }
      if (_locationController.text.trim().isNotEmpty) {
        updatedData['locationText'] = _locationController.text.trim();
      }

      // Handle images
      if (_newImages.isNotEmpty) {
        final storageService = FirebaseStorageService();
        final newImageUrls = await storageService.uploadPropertyImages(
          propertyId: widget.listingId,
          imageFiles: _newImages,
        );
        updatedData['images'] = [..._existingImages, ...newImageUrls];
      } else if (_existingImages.isNotEmpty) {
        updatedData['images'] = _existingImages;
      }

      await listingsRepo.update(widget.listingId, updatedData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث الإعلان بنجاح')),
        );
        context.pop();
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
    if (_isLoadingListing) {
      return Scaffold(
        appBar: AppBar(title: const Text('تعديل الإعلان')),
        body: const PageLoader(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('تعديل الإعلان')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<ListingType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(labelText: 'النوع *'),
                items: const [
                  DropdownMenuItem(value: ListingType.rent, child: Text('إيجار')),
                  DropdownMenuItem(value: ListingType.sale, child: Text('بيع')),
                ],
                onChanged: (value) => setState(() => _selectedType = value),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PropertyType>(
                initialValue: _selectedPropertyType,
                decoration: const InputDecoration(labelText: 'نوع العقار *'),
                items: const [
                  DropdownMenuItem(value: PropertyType.apartment, child: Text('شقة')),
                  DropdownMenuItem(value: PropertyType.house, child: Text('بيت')),
                  DropdownMenuItem(value: PropertyType.land, child: Text('أرض')),
                  DropdownMenuItem(value: PropertyType.shop, child: Text('محل')),
                  DropdownMenuItem(value: PropertyType.investment, child: Text('استثمار')),
                ],
                onChanged: (value) => setState(() => _selectedPropertyType = value),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'العنوان *',
                controller: _titleController,
                validator: (value) => value?.isEmpty ?? true ? 'يرجى إدخال العنوان' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'الوصف *',
                controller: _descriptionController,
                maxLines: 5,
                validator: (value) => value?.isEmpty ?? true ? 'يرجى إدخال الوصف' : null,
              ),
              const SizedBox(height: 16),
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
                label: 'السعر *',
                controller: _priceController,
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'يرجى إدخال السعر' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'عدد الغرف',
                controller: _bedroomsController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'عدد الحمامات',
                controller: _bathroomsController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'الموقع',
                controller: _locationController,
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('مفروش'),
                value: _furnished,
                onChanged: (value) => setState(() => _furnished = value ?? false),
              ),
              const SizedBox(height: 16),
              Text(
                'الصور',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              
              // Existing images
              if (_existingImages.isNotEmpty)
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _existingImages.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: _existingImages[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: 100,
                                  height: 100,
                                  color: Colors.grey[300],
                                  child: const Center(child: CircularProgressIndicator()),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  width: 100,
                                  height: 100,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.error),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () => _removeExistingImage(index),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              
              // New images
              if (_newImages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _newImages.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  _newImages[index],
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: IconButton(
                                  icon: const Icon(Icons.close, color: Colors.red),
                                  onPressed: () => _removeNewImage(index),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickImages,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('إضافة صور'),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'حفظ التعديلات',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

