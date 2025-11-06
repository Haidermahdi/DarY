import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../app/advanced_theme.dart';
import '../../app/demo_user.dart';
import '../../models/listing.dart';

/// 🏠 Request Property Screen
/// إنشاء طلب عقار مع خيارات النشر

class RequestPropertyScreen extends StatefulWidget {
  const RequestPropertyScreen({super.key});

  @override
  State<RequestPropertyScreen> createState() => _RequestPropertyScreenState();
}

class _RequestPropertyScreenState extends State<RequestPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Form fields
  String? _selectedCity;
  String? _selectedArea;
  PropertyType? _selectedPropertyType;
  ListingType? _selectedListingType;
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  final _minAreaController = TextEditingController();
  final _maxAreaController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _notesController = TextEditingController();

  // Publishing options
  bool _publishToBrokers = false;
  bool _publishToCompounds = false;
  bool _publishToMarket = false;

  bool _isSubmitting = false;

  final List<String> _cities = [
    'بغداد',
    'البصرة',
    'أربيل',
    'الموصل',
    'السليمانية',
    'النجف',
    'كربلاء',
    'بابل',
  ];

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minAreaController.dispose();
    _maxAreaController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_publishToBrokers && !_publishToCompounds && !_publishToMarket) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار وجهة واحدة على الأقل للنشر'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = _auth.currentUser;
      final userId = user?.uid ?? 'demo-user';
      final userName = user?.displayName ?? DemoUser.getUserDisplayName();

      final requestData = {
        'user_id': userId,
        'user_name': userName,
        'city': _selectedCity ?? '',
        'area': _selectedArea,
        'property_type': _selectedPropertyType?.value,
        'listing_type': _selectedListingType?.value,
        'min_price': _minPriceController.text.isNotEmpty
            ? double.tryParse(_minPriceController.text)
            : null,
        'max_price': _maxPriceController.text.isNotEmpty
            ? double.tryParse(_maxPriceController.text)
            : null,
        'min_area': _minAreaController.text.isNotEmpty
            ? double.tryParse(_minAreaController.text)
            : null,
        'max_area': _maxAreaController.text.isNotEmpty
            ? double.tryParse(_maxAreaController.text)
            : null,
        'bedrooms': _bedroomsController.text.isNotEmpty
            ? int.tryParse(_bedroomsController.text)
            : null,
        'bathrooms': _bathroomsController.text.isNotEmpty
            ? int.tryParse(_bathroomsController.text)
            : null,
        'notes': _notesController.text.trim(),
        'publish_to_brokers': _publishToBrokers,
        'publish_to_compounds': _publishToCompounds,
        'publish_to_market': _publishToMarket,
        'status': 'active',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      };

      // Save to requests collection
      final requestRef = await _firestore.collection('property_requests').add(requestData);

      // Publish to market if selected
      if (_publishToMarket) {
        await _firestore.collection('market_news').add({
          'author_id': userId,
          'author_name': userName,
          'author_photo': user?.photoURL ?? DemoUser.getUserPhotoURL(),
          'content': _buildMarketPostContent(),
          'type': 'property_request',
          'request_id': requestRef.id,
          'images': [],
          'documents': [],
          'likes': [],
          'comments_count': 0,
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إرسال طلبك بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _buildMarketPostContent() {
    final buffer = StringBuffer();
    buffer.writeln('🏠 طلب عقار');
    buffer.writeln('');
    
    if (_selectedCity != null) {
      buffer.writeln('📍 المدينة: $_selectedCity');
    }
    if (_selectedArea != null && _selectedArea!.isNotEmpty) {
      buffer.writeln('📍 المنطقة: $_selectedArea');
    }
    if (_selectedPropertyType != null) {
      buffer.writeln('🏘️ النوع: ${_getPropertyTypeName(_selectedPropertyType!)}');
    }
    if (_selectedListingType != null) {
      buffer.writeln('💼 الغرض: ${_selectedListingType == ListingType.sale ? "شراء" : "إيجار"}');
    }
    if (_minPriceController.text.isNotEmpty || _maxPriceController.text.isNotEmpty) {
      buffer.writeln('💰 السعر: ${_minPriceController.text.isNotEmpty ? _minPriceController.text : "أقل"} - ${_maxPriceController.text.isNotEmpty ? _maxPriceController.text : "أكثر"} دينار');
    }
    if (_minAreaController.text.isNotEmpty || _maxAreaController.text.isNotEmpty) {
      buffer.writeln('📐 المساحة: ${_minAreaController.text.isNotEmpty ? _minAreaController.text : "أقل"} - ${_maxAreaController.text.isNotEmpty ? _maxAreaController.text : "أكثر"} م²');
    }
    if (_bedroomsController.text.isNotEmpty) {
      buffer.writeln('🛏️ الغرف: ${_bedroomsController.text}');
    }
    if (_notesController.text.trim().isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('ملاحظات:');
      buffer.writeln(_notesController.text.trim());
    }
    
    return buffer.toString();
  }

  String _getPropertyTypeName(PropertyType type) {
    switch (type) {
      case PropertyType.apartment:
        return 'شقة';
      case PropertyType.house:
        return 'بيت';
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
      default:
        return type.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('اطلب عقارك'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(DarYSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(DarYSpacing.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      DarYAdvancedColors.primary,
                      DarYAdvancedColors.primaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(DarYRadius.xl),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, size: 48, color: Colors.white),
                    const SizedBox(width: DarYSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ابحث عن عقارك المثالي',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: DarYSpacing.xs),
                          Text(
                            'أدخل المواصفات وسنرسل طلبك للوسطاء والمجمعات',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Location Section
              _buildSectionTitle('الموقع'),
              const SizedBox(height: DarYSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _selectedCity,
                decoration: const InputDecoration(
                  labelText: 'المدينة *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                items: _cities.map((city) {
                  return DropdownMenuItem(value: city, child: Text(city));
                }).toList(),
                onChanged: (value) => setState(() => _selectedCity = value),
                validator: (value) => value == null ? 'الرجاء اختيار المدينة' : null,
              ),
              const SizedBox(height: DarYSpacing.md),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'المنطقة (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.map),
                ),
                onChanged: (value) => setState(() => _selectedArea = value),
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Property Type Section
              _buildSectionTitle('نوع العقار'),
              const SizedBox(height: DarYSpacing.md),
              DropdownButtonFormField<PropertyType>(
                initialValue: _selectedPropertyType,
                decoration: const InputDecoration(
                  labelText: 'نوع العقار (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
                items: PropertyType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_getPropertyTypeName(type)),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedPropertyType = value),
              ),
              const SizedBox(height: DarYSpacing.md),
              DropdownButtonFormField<ListingType>(
                initialValue: _selectedListingType,
                decoration: const InputDecoration(
                  labelText: 'الغرض (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
                items: const [
                  DropdownMenuItem(
                    value: ListingType.sale,
                    child: Text('شراء'),
                  ),
                  DropdownMenuItem(
                    value: ListingType.rent,
                    child: Text('إيجار'),
                  ),
                ],
                onChanged: (value) => setState(() => _selectedListingType = value),
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Price Section
              _buildSectionTitle('السعر'),
              const SizedBox(height: DarYSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minPriceController,
                      decoration: const InputDecoration(
                        labelText: 'الحد الأدنى',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: DarYSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _maxPriceController,
                      decoration: const InputDecoration(
                        labelText: 'الحد الأقصى',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Area Section
              _buildSectionTitle('المساحة'),
              const SizedBox(height: DarYSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minAreaController,
                      decoration: const InputDecoration(
                        labelText: 'الحد الأدنى (م²)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.square_foot),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: DarYSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _maxAreaController,
                      decoration: const InputDecoration(
                        labelText: 'الحد الأقصى (م²)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.square_foot),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Rooms Section
              _buildSectionTitle('الغرف والحمامات'),
              const SizedBox(height: DarYSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bedroomsController,
                      decoration: const InputDecoration(
                        labelText: 'عدد الغرف',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.bed),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: DarYSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _bathroomsController,
                      decoration: const InputDecoration(
                        labelText: 'عدد الحمامات',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.bathtub),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Notes Section
              _buildSectionTitle('ملاحظات إضافية'),
              const SizedBox(height: DarYSpacing.md),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'أضف أي ملاحظات أو متطلبات إضافية',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 4,
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Publishing Options Section
              _buildSectionTitle('وجهات النشر'),
              const SizedBox(height: DarYSpacing.md),
              Container(
                padding: const EdgeInsets.all(DarYSpacing.md),
                decoration: BoxDecoration(
                  color: DarYAdvancedColors.surface,
                  borderRadius: BorderRadius.circular(DarYRadius.md),
                  border: Border.all(color: DarYAdvancedColors.greyLight),
                ),
                child: Column(
                  children: [
                    CheckboxListTile(
                      title: const Text('إرسال للوسطاء العقاريين'),
                      subtitle: const Text('سيتم إرسال طلبك لجميع الوسطاء المعتمدين'),
                      value: _publishToBrokers,
                      onChanged: (value) => setState(() => _publishToBrokers = value ?? false),
                      activeColor: DarYAdvancedColors.primary,
                    ),
                    const Divider(),
                    CheckboxListTile(
                      title: const Text('إرسال للمجمعات السكنية'),
                      subtitle: const Text('سيتم إرسال طلبك لجميع المجمعات السكنية'),
                      value: _publishToCompounds,
                      onChanged: (value) => setState(() => _publishToCompounds = value ?? false),
                      activeColor: DarYAdvancedColors.primary,
                    ),
                    const Divider(),
                    CheckboxListTile(
                      title: const Text('نشر في بورصة العقار'),
                      subtitle: const Text('سيتم نشر طلبك كخبر في بورصة العقار'),
                      value: _publishToMarket,
                      onChanged: (value) => setState(() => _publishToMarket = value ?? false),
                      activeColor: DarYAdvancedColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DarYAdvancedColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: DarYSpacing.md),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(DarYRadius.md),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'إرسال الطلب',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),

              const SizedBox(height: DarYSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textDark,
          ),
    );
  }
}

