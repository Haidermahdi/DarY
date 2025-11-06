import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/advanced_theme.dart';
import '../../data/compound_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/compound.dart';

/// 🏢 Compound Profile Screen
class CompoundProfileScreen extends StatefulWidget {
  const CompoundProfileScreen({super.key, required this.compoundId});

  final String compoundId;

  @override
  State<CompoundProfileScreen> createState() => _CompoundProfileScreenState();
}

class _CompoundProfileScreenState extends State<CompoundProfileScreen>
    with SingleTickerProviderStateMixin {
  final CompoundRepository _repository = CompoundRepository();

  Compound? _compound;
  List<CompoundUnit> _units = [];
  List<CompoundPaymentPlan> _paymentPlans = [];

  bool _isLoading = true;
  bool _hasError = false;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final compound = await _repository.getCompoundById(widget.compoundId);
      if (compound == null) {
        setState(() {
          _compound = null;
          _isLoading = false;
        });
        return;
      }

      // محاولة جلب الوحدات من Firestore أولاً، ثم من compound.units
      List<CompoundUnit> units = [];
      try {
        units = await _repository.fetchUnits(widget.compoundId);
      } catch (e) {
        debugPrint('⚠️ Could not fetch units from Firestore, using compound.units: $e');
      }
      
      // إذا لم توجد وحدات من Firestore، استخدم البيانات من compound
      if (units.isEmpty && compound.units.isNotEmpty) {
        units = compound.units.asMap().entries.map((entry) {
          final index = entry.key;
          final unitData = entry.value;
          return CompoundUnit.fromJson({
            ...unitData,
            'id': 'unit_${compound.id}_$index',
            'compound_id': compound.id,
          });
        }).toList();
        debugPrint('✅ Loaded ${units.length} units from compound data');
      }

      // محاولة جلب خطط الدفع من Firestore أولاً، ثم من compound.paymentPlans
      List<CompoundPaymentPlan> paymentPlans = [];
      try {
        paymentPlans = await _repository.fetchPaymentPlans(widget.compoundId);
      } catch (e) {
        debugPrint('⚠️ Could not fetch payment plans from Firestore, using compound.paymentPlans: $e');
      }
      
      // إذا لم توجد خطط من Firestore، استخدم البيانات من compound
      if (paymentPlans.isEmpty && compound.paymentPlans.isNotEmpty) {
        paymentPlans = compound.paymentPlans.asMap().entries.map((entry) {
          final index = entry.key;
          final planData = entry.value;
          return CompoundPaymentPlan.fromJson({
            ...planData,
            'id': 'plan_${compound.id}_$index',
            'compound_id': compound.id,
          });
        }).toList();
        debugPrint('✅ Loaded ${paymentPlans.length} payment plans from compound data');
      }

      setState(() {
        _compound = compound;
        _units = units;
        _paymentPlans = paymentPlans;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
      debugPrint('Error loading compound profile: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: Text(l10n.compoundsDetailsTitle),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _loadData(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
              ? _ErrorState(onRetry: _loadData)
              : _compound == null
                  ? _NotFoundState(onBack: () => context.pop())
                  : NestedScrollView(
                      headerSliverBuilder: (context, innerBoxIsScrolled) {
                        return [
                          SliverToBoxAdapter(
                            child: _CompoundHeader(compound: _compound!),
                          ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _TabsHeader(
                              tabBar: TabBar(
                                controller: _tabController,
                                labelColor: DarYAdvancedColors.primary,
                                unselectedLabelColor: DarYAdvancedColors.textSecondary,
                                indicatorColor: DarYAdvancedColors.primary,
                                tabs: [
                                  Tab(text: l10n.compoundUnitsTab(_units.length)),
                                  Tab(text: l10n.compoundPaymentPlansTab(_paymentPlans.length)),
                                ],
                              ),
                            ),
                          ),
                        ];
                      },
                      body: TabBarView(
                        controller: _tabController,
                        children: [
                          _UnitsTab(units: _units),
                          _PaymentPlansTab(plans: _paymentPlans),
                        ],
                      ),
                    ),
    );
  }
}

class _CompoundHeader extends StatelessWidget {
  const _CompoundHeader({required this.compound});

  final Compound compound;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compound.coverImage != null)
          CachedNetworkImage(
            imageUrl: compound.coverImage!,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
          )
        else
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: DarYAdvancedColors.primary.withOpacity(0.2),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(DarYRadius.xl)),
            ),
            child: const Center(
              child: Icon(Icons.apartment_rounded, size: 72, color: DarYAdvancedColors.primary),
            ),
          ),

        Padding(
          padding: const EdgeInsets.all(DarYSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      compound.nameAr.isNotEmpty ? compound.nameAr : compound.nameEn,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  _StatusChip(status: compound.status),
                ],
              ),
              const SizedBox(height: DarYSpacing.sm),
              Row(
                children: [
                  const Icon(Icons.place_rounded, size: 18, color: DarYAdvancedColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    '${compound.city ?? l10n.cityUnknown}${compound.areaName != null ? " • ${compound.areaName}" : ''}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: DarYSpacing.sm),
              if (compound.description != null && compound.description!.isNotEmpty) ...[
                Text(
                  compound.description!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: DarYAdvancedColors.textSecondary,
                      ),
                ),
                const SizedBox(height: DarYSpacing.md),
              ],

              Wrap(
                spacing: DarYSpacing.md,
                runSpacing: DarYSpacing.sm,
                children: [
                  if (compound.startingPrice != null)
                    _HeaderInfoTile(
                      icon: Icons.attach_money,
                      label: l10n.startingPrice,
                      value: '${compound.startingPrice!.toStringAsFixed(0)} ${compound.currency ?? 'USD'}',
                    ),
                  if (compound.minArea != null && compound.maxArea != null)
                    _HeaderInfoTile(
                      icon: Icons.straighten_rounded,
                      label: l10n.area,
                      value: '${compound.minArea!.toStringAsFixed(0)} - ${compound.maxArea!.toStringAsFixed(0)} m²',
                    ),
                  if (compound.deliveryDate != null)
                    _HeaderInfoTile(
                      icon: Icons.calendar_today,
                      label: l10n.deliveryDate,
                      value: '${compound.deliveryDate!.year}-${compound.deliveryDate!.month.toString().padLeft(2, '0')}',
                    ),
                ],
              ),

              if (compound.amenities.isNotEmpty) ...[
                const SizedBox(height: DarYSpacing.md),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: DarYAdvancedColors.accent, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      l10n.amenities,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DarYSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: compound.amenities.map((amenity) {
                    final amenityIcon = _getAmenityIcon(amenity);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: DarYAdvancedColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(DarYRadius.md),
                        border: Border.all(
                          color: DarYAdvancedColors.primary.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            amenityIcon,
                            size: 18,
                            color: DarYAdvancedColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            amenity,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: DarYAdvancedColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  IconData _getAmenityIcon(String amenity) {
    final lowerAmenity = amenity.toLowerCase();
    if (lowerAmenity.contains('مسبح') || lowerAmenity.contains('سباحة')) {
      return Icons.pool;
    } else if (lowerAmenity.contains('صالة') || lowerAmenity.contains('رياض') || lowerAmenity.contains('جيم')) {
      return Icons.fitness_center;
    } else if (lowerAmenity.contains('حديقة')) {
      return Icons.park;
    } else if (lowerAmenity.contains('ملاعب') || lowerAmenity.contains('أطفال')) {
      return Icons.sports_soccer;
    } else if (lowerAmenity.contains('أمن')) {
      return Icons.security;
    } else if (lowerAmenity.contains('موقف') || lowerAmenity.contains('مواقف')) {
      return Icons.local_parking;
    } else if (lowerAmenity.contains('مطعم') || lowerAmenity.contains('مقه')) {
      return Icons.restaurant;
    } else if (lowerAmenity.contains('تسوق') || lowerAmenity.contains('سوق')) {
      return Icons.shopping_cart;
    } else if (lowerAmenity.contains('مسجد')) {
      return Icons.mosque;
    } else if (lowerAmenity.contains('إطلالة') || lowerAmenity.contains('نهر') || lowerAmenity.contains('بحر')) {
      return Icons.water;
    } else if (lowerAmenity.contains('كورنيش') || lowerAmenity.contains('شاطئ')) {
      return Icons.beach_access;
    } else if (lowerAmenity.contains('نادي')) {
      return Icons.sports_tennis;
    } else if (lowerAmenity.contains('مصعد')) {
      return Icons.elevator;
    } else if (lowerAmenity.contains('مولد') || lowerAmenity.contains('كهرباء')) {
      return Icons.power;
    } else if (lowerAmenity.contains('بانورام') || lowerAmenity.contains('مطل')) {
      return Icons.panorama;
    } else {
      return Icons.check_circle_outline;
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final CompoundStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = status == CompoundStatus.completed
        ? l10n.statusCompleted
        : l10n.statusUnderConstruction;
    final color = status == CompoundStatus.completed
        ? DarYAdvancedColors.success
        : DarYAdvancedColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white),
      ),
    );
  }
}

class _HeaderInfoTile extends StatelessWidget {
  const _HeaderInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: DarYAdvancedColors.primary),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: DarYAdvancedColors.textSecondary,
                  ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UnitsTab extends StatelessWidget {
  const _UnitsTab({required this.units});

  final List<CompoundUnit> units;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (units.isEmpty) {
      return Center(
        child: Text(l10n.noUnitsAvailable),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(DarYSpacing.md),
      itemCount: units.length,
      itemBuilder: (context, index) {
        final unit = units[index];
        return Card(
          margin: const EdgeInsets.only(bottom: DarYSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DarYRadius.lg)),
          child: Padding(
            padding: const EdgeInsets.all(DarYSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // العنوان مع الفئة والطابق
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      unit.type == CompoundUnitType.villa ? Icons.villa : Icons.apartment,
                      color: DarYAdvancedColors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unit.type == CompoundUnitType.villa ? 'فيلا' : 'شقة',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (unit.floor != null)
                            Text(
                              'الطابق: ${unit.floor}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: DarYAdvancedColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // شارة الفئة
                    if (unit.category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              _getCategoryColor(unit.category!),
                              _getCategoryColor(unit.category!).withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(DarYRadius.md),
                          boxShadow: [
                            BoxShadow(
                              color: _getCategoryColor(unit.category!).withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              unit.category == 'A' ? Icons.workspace_premium : 
                              unit.category == 'B' ? Icons.star : Icons.star_half,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'فئة ${unit.category}',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: DarYSpacing.md),

                // الوصف
                if (unit.description != null && unit.description!.isNotEmpty) ...[
                  Text(
                    unit.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: DarYAdvancedColors.textSecondary,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: DarYSpacing.md),
                ],

                // السعر البارز
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        DarYAdvancedColors.primary,
                        DarYAdvancedColors.primary.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(DarYRadius.md),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.payments, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'السعر:',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${_formatPrice(unit.price)} ${unit.currency}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: DarYSpacing.md),

                // المعلومات الأساسية
                Container(
                  padding: const EdgeInsets.all(DarYSpacing.md),
                  decoration: BoxDecoration(
                    color: DarYAdvancedColors.greyLight.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(DarYRadius.md),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildUnitSpec(Icons.king_bed_rounded, '${unit.bedrooms}', 'غرف نوم', context),
                      Container(width: 1, height: 40, color: DarYAdvancedColors.grey.withOpacity(0.3)),
                      _buildUnitSpec(Icons.bathtub_rounded, '${unit.bathrooms}', 'حمام', context),
                      Container(width: 1, height: 40, color: DarYAdvancedColors.grey.withOpacity(0.3)),
                      _buildUnitSpec(Icons.square_foot, '${unit.area.toInt()}', 'م²', context),
                    ],
                  ),
                ),

                // المميزات
                if (unit.features.isNotEmpty) ...[
                  const SizedBox(height: DarYSpacing.md),
                  const Divider(),
                  const SizedBox(height: DarYSpacing.sm),
                  Text(
                    '✨ المميزات الخاصة:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: DarYSpacing.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: unit.features.map((feature) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: DarYAdvancedColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(DarYRadius.md),
                          border: Border.all(
                            color: DarYAdvancedColors.success.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 16,
                              color: DarYAdvancedColors.success,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              feature,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ).animate().fadeIn(delay: (50 * index).ms).slideY(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildUnitSpec(IconData icon, String value, String label, BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: DarYAdvancedColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.primary,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: DarYAdvancedColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'A':
        return const Color(0xFFFFD700); // ذهبي
      case 'B':
        return const Color(0xFF9E9E9E); // فضي
      case 'C':
        return const Color(0xFFCD7F32); // برونزي
      default:
        return DarYAdvancedColors.grey;
    }
  }

  String _formatPrice(num price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)} مليون';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)} ألف';
    }
    return price.toStringAsFixed(0);
  }
}

class _PaymentPlansTab extends StatelessWidget {
  const _PaymentPlansTab({required this.plans});

  final List<CompoundPaymentPlan> plans;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (plans.isEmpty) {
      return Center(
        child: Text(l10n.noPaymentPlans),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(DarYSpacing.md),
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final plan = plans[index];
        return Card(
          margin: const EdgeInsets.only(bottom: DarYSpacing.md),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DarYRadius.lg)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DarYRadius.lg),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  DarYAdvancedColors.primary.withOpacity(0.02),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(DarYSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اسم الخطة
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: DarYAdvancedColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(DarYRadius.md),
                        ),
                        child: const Icon(
                          Icons.credit_card,
                          color: DarYAdvancedColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          plan.name ?? l10n.paymentPlanTitle(index + 1),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: DarYAdvancedColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: DarYSpacing.md),

                  // تفاصيل الخطة
                  Container(
                    padding: const EdgeInsets.all(DarYSpacing.md),
                    decoration: BoxDecoration(
                      color: DarYAdvancedColors.greyLight.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(DarYRadius.md),
                    ),
                    child: Column(
                      children: [
                        if (plan.downPaymentPercent != null)
                          _buildPlanDetail(
                            Icons.payments,
                            'الدفعة الأولى',
                            '${plan.downPaymentPercent}%',
                            context,
                          ),
                        if (plan.numberOfMonths != null && plan.numberOfMonths! > 0) ...[
                          const SizedBox(height: DarYSpacing.sm),
                          const Divider(height: 1),
                          const SizedBox(height: DarYSpacing.sm),
                          _buildPlanDetail(
                            Icons.event_repeat,
                            'التقسيط',
                            '${plan.numberOfMonths} شهر',
                            context,
                          ),
                        ],
                      ],
                    ),
                  ),

                  // الوصف/التفاصيل
                  if (plan.description != null && plan.description!.isNotEmpty) ...[
                    const SizedBox(height: DarYSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(DarYSpacing.md),
                      decoration: BoxDecoration(
                        color: DarYAdvancedColors.info.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(DarYRadius.md),
                        border: Border.all(
                          color: DarYAdvancedColors.info.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: DarYAdvancedColors.info,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              plan.description!,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: DarYAdvancedColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ).animate().fadeIn(delay: (70 * index).ms).slideY(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildPlanDetail(IconData icon, String label, String value, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: DarYAdvancedColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: DarYAdvancedColors.textSecondary,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.primary,
          ),
        ),
      ],
    );
  }
}

class _PlanChip extends StatelessWidget {
  const _PlanChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.greyLight,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: DarYAdvancedColors.textSecondary),
          const SizedBox(width: 4),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader({required this.tabBar});

  final TabBar tabBar;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: DarYAdvancedColors.background,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant _TabsHeader oldDelegate) => false;
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 80, color: DarYAdvancedColors.error),
          const SizedBox(height: DarYSpacing.md),
          Text(l10n.errorOccurred, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: DarYSpacing.sm),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _NotFoundState extends StatelessWidget {
  const _NotFoundState({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.apartment_outlined, size: 80, color: DarYAdvancedColors.textSecondary),
          const SizedBox(height: DarYSpacing.md),
          Text(l10n.compoundNotFound, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: DarYSpacing.sm),
          TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(l10n.goBack),
          ),
        ],
      ),
    );
  }
}
