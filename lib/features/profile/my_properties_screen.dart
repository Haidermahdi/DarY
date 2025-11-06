import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../app/advanced_theme.dart';
import '../../models/listing.dart';
import '../../providers/auth_provider.dart';

/// 🏠 My Properties Screen
/// Owner's listings management with demo data fallback

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  List<Listing> _myProperties = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMyProperties();
  }

  Future<void> _loadMyProperties() async {
    setState(() => _isLoading = true);
    
    try {
      // Load demo properties from JSON
      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/advanced_properties.json');
      } catch (e) {
        jsonString = await rootBundle.loadString('assets/seed_data.json');
      }

      final jsonData = json.decode(jsonString);
      final jsonList = jsonData is List ? jsonData : (jsonData['properties'] as List);

      // Take first 3 properties as demo user's properties
      final allListings = jsonList.map((json) => Listing.fromJson(json)).toList();
      _myProperties = allListings.take(3).toList();

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error loading my properties: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('عقاراتي'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('ميزة إضافة عقار قريباً'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'إضافة عقار جديد',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _myProperties.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.home_work_outlined,
                        size: 80,
                        color: DarYAdvancedColors.textTertiary,
                      ),
                      const SizedBox(height: DarYSpacing.md),
                      const Text(
                        'لا توجد عقارات',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.sm),
                      Text(
                        'ابدأ بإضافة أول عقار لك',
                        style: TextStyle(
                          color: DarYAdvancedColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.xl),
                      ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('ميزة إضافة عقار قريباً')),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة عقار'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DarYAdvancedColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: DarYSpacing.xl,
                            vertical: DarYSpacing.md,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(DarYSpacing.md),
                  itemCount: _myProperties.length,
                  separatorBuilder: (_, __) => const SizedBox(height: DarYSpacing.md),
                  itemBuilder: (context, index) {
                    final listing = _myProperties[index];
                    return _buildPropertyCard(context, listing);
                  },
                ),
    );
  }

  Widget _buildPropertyCard(BuildContext context, Listing listing) {
    final formatter = NumberFormat('#,###', 'ar');
    
    return InkWell(
      onTap: () => context.push('/listing/${listing.id}'),
      borderRadius: BorderRadius.circular(DarYRadius.lg),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(DarYRadius.lg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Image
            if (listing.images.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(DarYRadius.lg),
                ),
                child: CachedNetworkImage(
                  imageUrl: listing.images.first,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: DarYAdvancedColors.greyLight,
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: DarYAdvancedColors.greyLight,
                    child: const Icon(
                      Icons.home_rounded,
                      size: 60,
                      color: DarYAdvancedColors.grey,
                    ),
                  ),
                ),
              ),
            
            // Details
            Padding(
              padding: const EdgeInsets.all(DarYSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          listing.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildStatusBadge(listing.status),
                    ],
                  ),
                  const SizedBox(height: DarYSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: DarYAdvancedColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        listing.city,
                        style: TextStyle(
                          color: DarYAdvancedColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DarYSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${formatter.format(listing.price)} د.ع',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: DarYAdvancedColors.primary,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.remove_red_eye_outlined,
                            size: 18,
                            color: DarYAdvancedColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${listing.viewCount}',
                            style: TextStyle(
                              color: DarYAdvancedColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: DarYSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('ميزة التعديل قريباً')),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('تعديل'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: DarYAdvancedColors.primary,
                            side: const BorderSide(color: DarYAdvancedColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: DarYSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _showDeleteConfirmation(context, listing);
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('حذف'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: DarYAdvancedColors.error,
                            side: const BorderSide(color: DarYAdvancedColors.error),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ListingStatus status) {
    Color color;
    String text;

    switch (status) {
      case ListingStatus.active:
        color = DarYAdvancedColors.success;
        text = 'نشط';
        break;
      case ListingStatus.paused:
        color = Colors.orange;
        text = 'متوقف';
        break;
      case ListingStatus.closed:
        color = DarYAdvancedColors.error;
        text = 'مغلق';
        break;
      default:
        color = DarYAdvancedColors.grey;
        text = 'غير معروف';
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.sm,
        vertical: DarYSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(DarYRadius.sm),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Listing listing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف "${listing.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('ميزة الحذف قريباً')),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: DarYAdvancedColors.error,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
