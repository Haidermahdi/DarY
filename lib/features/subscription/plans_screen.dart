import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../app/advanced_theme.dart';
import '../../providers/auth_provider.dart';
import '../../core/localization/locale_controller.dart';

/// 💎 Subscription Plans Screen
/// Display and manage subscription plans

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _plans = [];
  bool _isLoading = true;
  String? _currentPlanId;

  @override
  void initState() {
    super.initState();
    _loadPlans();
    _loadCurrentPlan();
  }

  Future<void> _loadPlans() async {
    try {
      final snapshot = await _firestore
          .collection('plans')
          .where('active', isEqualTo: true)
          .orderBy('price', descending: false)
          .get();

      setState(() {
        _plans = snapshot.docs.map((doc) => {
          ...doc.data(),
          'id': doc.id,
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading plans: $e');
      setState(() {
        _isLoading = false;
        // Fallback plans if Firestore fails
        _plans = [
          {
            'id': 'free',
            'title': 'خطة مجانية',
            'titleEn': 'Free Plan',
            'price': 0,
            'currency': 'IQD',
            'maxListings': 3,
            'maxImagesPerListing': 5,
            'features': ['عرض أساسي', '5 صور لكل عقار'],
            'featuresEn': ['Basic listing', '5 images per property'],
          },
          {
            'id': 'pro',
            'title': 'خطة برو',
            'titleEn': 'Pro Plan',
            'price': 25000,
            'currency': 'IQD',
            'maxListings': 20,
            'maxImagesPerListing': 20,
            'features': ['عرض مميز', '20 صورة لكل عقار', 'تحليل الأداء', 'دعم فني'],
            'featuresEn': ['Featured listing', '20 images per property', 'Performance analytics', 'Support'],
          },
          {
            'id': 'agency',
            'title': 'خطة وكالة',
            'titleEn': 'Agency Plan',
            'price': 100000,
            'currency': 'IQD',
            'maxListings': -1,
            'maxImagesPerListing': 50,
            'features': ['عرض مميز', 'عدد غير محدود من العقارات', '50 صورة لكل عقار', 'تحليل متقدم', 'دعم فني مخصص'],
            'featuresEn': ['Featured listing', 'Unlimited properties', '50 images per property', 'Advanced analytics', 'Dedicated support'],
          },
        ];
      });
    }
  }

  Future<void> _loadCurrentPlan() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.userId;
      
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        setState(() {
          _currentPlanId = data?['plan'] ?? 'free';
        });
      }
    } catch (e) {
      debugPrint('Error loading current plan: $e');
    }
  }

  Future<void> _subscribeToPlan(String planId) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.userId;
      
      await _firestore.collection('users').doc(userId).update({
        'plan': planId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      setState(() {
        _currentPlanId = planId;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ تم الاشتراك في الخطة بنجاح'),
            backgroundColor: DarYAdvancedColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطأ: ${e.toString()}'),
            backgroundColor: DarYAdvancedColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localeController = Provider.of<LocaleController>(context);
    final isArabic = localeController.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: Text(isArabic ? 'الباقات والاشتراكات' : 'Subscription Plans'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(DarYSpacing.lg),
              itemCount: _plans.length,
              itemBuilder: (context, index) {
                final plan = _plans[index];
                final isCurrentPlan = plan['id'] == _currentPlanId;
                final isPro = plan['id'] == 'pro';
                final isAgency = plan['id'] == 'agency';
                
                return Container(
                  margin: const EdgeInsets.only(bottom: DarYSpacing.lg),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(DarYRadius.xl),
                    border: Border.all(
                      color: isCurrentPlan
                          ? DarYAdvancedColors.primary
                          : DarYAdvancedColors.greyLight,
                      width: isCurrentPlan ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(DarYSpacing.lg),
                        decoration: BoxDecoration(
                          color: isPro || isAgency
                              ? DarYAdvancedColors.primary
                              : DarYAdvancedColors.greyLight,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(DarYRadius.xl),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isArabic ? plan['title'] : plan['titleEn'],
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: isPro || isAgency
                                        ? Colors.white
                                        : DarYAdvancedColors.textDark,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (isCurrentPlan) ...[
                                  const SizedBox(height: DarYSpacing.xs),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: DarYSpacing.sm,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      isArabic ? 'الخطة الحالية' : 'Current Plan',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (isPro || isAgency)
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                      // Price
                      Padding(
                        padding: const EdgeInsets.all(DarYSpacing.lg),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan['price'] == 0
                                  ? (isArabic ? 'مجاني' : 'Free')
                                  : '${plan['price']} ${plan['currency']}',
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: DarYAdvancedColors.primary,
                              ),
                            ),
                            if (plan['price'] > 0) ...[
                              const SizedBox(width: 4),
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  isArabic ? '/شهر' : '/month',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: DarYAdvancedColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      // Features
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic ? 'المميزات:' : 'Features:',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: DarYSpacing.md),
                            ...((isArabic ? plan['features'] : plan['featuresEn']) as List)
                                .map((feature) => Padding(
                                      padding: const EdgeInsets.only(bottom: DarYSpacing.sm),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: DarYAdvancedColors.success,
                                            size: 20,
                                          ),
                                          const SizedBox(width: DarYSpacing.sm),
                                          Expanded(
                                            child: Text(
                                              feature.toString(),
                                              style: theme.textTheme.bodyMedium,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: DarYSpacing.lg),
                      
                      // Limits
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.lg),
                        child: Row(
                          children: [
                            _buildLimitChip(
                              context,
                              isArabic ? 'عقارات' : 'Properties',
                              plan['maxListings'] == -1
                                  ? (isArabic ? 'غير محدود' : 'Unlimited')
                                  : '${plan['maxListings']}',
                            ),
                            const SizedBox(width: DarYSpacing.sm),
                            _buildLimitChip(
                              context,
                              isArabic ? 'صور' : 'Images',
                              '${plan['maxImagesPerListing']}',
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: DarYSpacing.lg),
                      
                      // Subscribe Button
                      if (!isCurrentPlan)
                        Padding(
                          padding: const EdgeInsets.all(DarYSpacing.lg),
                          child: SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () => _subscribeToPlan(plan['id']),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isPro || isAgency
                                    ? DarYAdvancedColors.primary
                                    : DarYAdvancedColors.grey,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(DarYRadius.lg),
                                ),
                              ),
                              child: Text(
                                isArabic ? 'اشترك الآن' : 'Subscribe Now',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      
                      if (isCurrentPlan)
                        Padding(
                          padding: const EdgeInsets.all(DarYSpacing.lg),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: DarYSpacing.md),
                            decoration: BoxDecoration(
                              color: DarYAdvancedColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(DarYRadius.lg),
                              border: Border.all(
                                color: DarYAdvancedColors.primary,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              isArabic ? 'الخطة الحالية' : 'Current Plan',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: DarYAdvancedColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildLimitChip(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.md,
        vertical: DarYSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.greyLight,
        borderRadius: BorderRadius.circular(DarYRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: DarYAdvancedColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
