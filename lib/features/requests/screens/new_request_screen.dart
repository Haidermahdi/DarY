import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../models/request.dart';
import '../../../models/listing.dart';
import '../../../repositories/requests_repo.dart';
import '../../../repositories/auth_repo.dart';
import '../../common/app_button.dart';
import '../../common/app_text_field.dart';

class NewRequestScreen extends ConsumerStatefulWidget {
  const NewRequestScreen({super.key});

  @override
  ConsumerState<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends ConsumerState<NewRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();
  final _areaController = TextEditingController();
  final _budgetMinController = TextEditingController();
  final _budgetMaxController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _noteController = TextEditingController();

  RequestIntent? _selectedIntent;
  PropertyType? _selectedPropertyType;
  bool _isLoading = false;

  @override
  void dispose() {
    _cityController.dispose();
    _areaController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    _bedroomsController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedIntent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تحديد النوع')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepoProvider);
      if (authRepo == null) {
        throw Exception('يجب تسجيل الدخول');
      }

      final requestsRepo = ref.read(requestsRepoProvider);

      final request = Request(
        id: const Uuid().v4(),
        userId: authRepo.id,
        intent: _selectedIntent!,
        propertyType: _selectedPropertyType,
        city: _cityController.text.trim(),
        area: _areaController.text.trim().isEmpty
            ? null
            : _areaController.text.trim(),
        budgetMin: _budgetMinController.text.trim().isEmpty
            ? null
            : double.tryParse(_budgetMinController.text.trim()),
        budgetMax: _budgetMaxController.text.trim().isEmpty
            ? null
            : double.tryParse(_budgetMaxController.text.trim()),
        bedroomsMin: _bedroomsController.text.trim().isEmpty
            ? null
            : int.tryParse(_bedroomsController.text.trim()),
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        createdAt: DateTime.now(),
      );

      await requestsRepo.create(request);

      if (mounted) {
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
      appBar: AppBar(title: const Text('طلب جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<RequestIntent>(
                initialValue: _selectedIntent,
                decoration: const InputDecoration(labelText: 'النوع *'),
                items: const [
                  DropdownMenuItem(value: RequestIntent.rent, child: Text('إيجار')),
                  DropdownMenuItem(value: RequestIntent.buy, child: Text('شراء')),
                ],
                onChanged: (value) => setState(() => _selectedIntent = value),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PropertyType>(
                initialValue: _selectedPropertyType,
                decoration: const InputDecoration(labelText: 'نوع العقار'),
                items: const [
                  DropdownMenuItem(value: PropertyType.apartment, child: Text('شقة')),
                  DropdownMenuItem(value: PropertyType.house, child: Text('بيت')),
                  DropdownMenuItem(value: PropertyType.land, child: Text('أرض')),
                ],
                onChanged: (value) =>
                    setState(() => _selectedPropertyType = value),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'المدينة *',
                controller: _cityController,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'يرجى إدخال المدينة' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'المنطقة',
                controller: _areaController,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'الحد الأدنى للميزانية',
                controller: _budgetMinController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'الحد الأقصى للميزانية',
                controller: _budgetMaxController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'عدد الغرف',
                controller: _bedroomsController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'ملاحظات',
                controller: _noteController,
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'إنشاء الطلب',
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

