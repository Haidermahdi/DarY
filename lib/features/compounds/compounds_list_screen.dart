import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/advanced_theme.dart';
import '../../data/compound_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/compound.dart';

/// 🏙️ Compounds List Screen
/// Displays residential compounds with filters and quick search
class CompoundsListScreen extends StatefulWidget {
  const CompoundsListScreen({super.key});

  @override
  State<CompoundsListScreen> createState() => _CompoundsListScreenState();
}

class _CompoundsListScreenState extends State<CompoundsListScreen> {
  final CompoundRepository _repository = CompoundRepository();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  final List<Compound> _compounds = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;

  static const int _pageSize = 10; // Load 10 items at a time

  String? _selectedCity;
  int? _selectedBedrooms;
  num? _selectedMaxPrice;
  CompoundStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadCompounds(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadCompounds();
      }
    }
  }

  Future<void> _loadCompounds({bool reset = false}) async {
    if (reset) {
      setState(() {
        _compounds.clear();
        _isLoading = true;
        _hasError = false;
        _hasMore = true;
        _lastDocument = null;
      });
    } else {
      if (_isLoadingMore || !_hasMore) return;
      setState(() => _isLoadingMore = true);
    }

    try {
      final results = await _repository.fetchCompounds(
        city: _selectedCity,
        maxBedrooms: _selectedBedrooms,
        maxPrice: _selectedMaxPrice,
        status: _selectedStatus,
        limit: _pageSize,
        startAfter: _lastDocument,
      );

      if (results.isEmpty) {
        setState(() {
          _hasMore = false;
          _isLoading = false;
          _isLoadingMore = false;
        });
        return;
      }

      if (_searchController.text.isNotEmpty) {
        final query = _searchController.text.toLowerCase();
        final filtered = results.where((compound) {
          return compound.nameAr.toLowerCase().contains(query) ||
              compound.nameEn.toLowerCase().contains(query) ||
              (compound.city ?? '').toLowerCase().contains(query);
        }).toList();
        
        setState(() {
          _compounds.addAll(filtered);
          _isLoading = false;
          _isLoadingMore = false;
          _hasMore = filtered.length == _pageSize;
          if (filtered.isNotEmpty) {
            // Get last document for pagination (simplified for JSON fallback)
            _lastDocument = null;
          }
        });
      } else {
        setState(() {
          _compounds.addAll(results);
          _isLoading = false;
          _isLoadingMore = false;
          _hasMore = results.length == _pageSize;
          if (results.isNotEmpty) {
            // Get last document for pagination (simplified for JSON fallback)
            _lastDocument = null;
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _hasError = true;
      });
      debugPrint('Error loading compounds: $e');
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _loadCompounds(reset: true);
    });
  }

  void _showFilters() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DarYRadius.xl)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: DarYSpacing.lg,
            right: DarYSpacing.lg,
            top: DarYSpacing.lg,
            bottom: MediaQuery.of(context).viewInsets.bottom + DarYSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.compoundFilters,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _selectedCity = null;
                        _selectedBedrooms = null;
                        _selectedMaxPrice = null;
                        _selectedStatus = null;
                      });
                      setState(() {
                        _selectedCity = null;
                        _selectedBedrooms = null;
                        _selectedMaxPrice = null;
                        _selectedStatus = null;
                      });
                      _loadCompounds();
                    },
                    child: Text(l10n.reset),
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.lg),

              Text(
                l10n.city,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DarYSpacing.sm),
              Wrap(
                spacing: DarYSpacing.sm,
                runSpacing: DarYSpacing.sm,
                children: [
                  _buildChoiceChip(setModalState, l10n.cityBaghdad, _selectedCity == l10n.cityBaghdad, () {
                    setModalState(() => _selectedCity = l10n.cityBaghdad);
                  }),
                  _buildChoiceChip(setModalState, l10n.cityErbil, _selectedCity == l10n.cityErbil, () {
                    setModalState(() => _selectedCity = l10n.cityErbil);
                  }),
                  _buildChoiceChip(setModalState, l10n.cityBasra, _selectedCity == l10n.cityBasra, () {
                    setModalState(() => _selectedCity = l10n.cityBasra);
                  }),
                  _buildChoiceChip(setModalState, l10n.cityAll, _selectedCity == null, () {
                    setModalState(() => _selectedCity = null);
                  }),
                ],
              ),

              const SizedBox(height: DarYSpacing.lg),

              Text(
                l10n.bedrooms,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DarYSpacing.sm),
              Wrap(
                spacing: DarYSpacing.sm,
                children: [
                  _buildNumericFilterChip(setModalState, '1+', _selectedBedrooms == 1, () {
                    setModalState(() => _selectedBedrooms = 1);
                  }),
                  _buildNumericFilterChip(setModalState, '2+', _selectedBedrooms == 2, () {
                    setModalState(() => _selectedBedrooms = 2);
                  }),
                  _buildNumericFilterChip(setModalState, '3+', _selectedBedrooms == 3, () {
                    setModalState(() => _selectedBedrooms = 3);
                  }),
                  _buildNumericFilterChip(setModalState, '4+', _selectedBedrooms == 4, () {
                    setModalState(() => _selectedBedrooms = 4);
                  }),
                  _buildNumericFilterChip(setModalState, l10n.any, _selectedBedrooms == null, () {
                    setModalState(() => _selectedBedrooms = null);
                  }),
                ],
              ),

              const SizedBox(height: DarYSpacing.lg),

              Text(
                l10n.price,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DarYSpacing.sm),
              Wrap(
                spacing: DarYSpacing.sm,
                children: [
                  _buildNumericFilterChip(setModalState, '≤ 100k', _selectedMaxPrice == 100000, () {
                    setModalState(() => _selectedMaxPrice = 100000);
                  }),
                  _buildNumericFilterChip(setModalState, '≤ 150k', _selectedMaxPrice == 150000, () {
                    setModalState(() => _selectedMaxPrice = 150000);
                  }),
                  _buildNumericFilterChip(setModalState, '≤ 250k', _selectedMaxPrice == 250000, () {
                    setModalState(() => _selectedMaxPrice = 250000);
                  }),
                  _buildNumericFilterChip(setModalState, l10n.any, _selectedMaxPrice == null, () {
                    setModalState(() => _selectedMaxPrice = null);
                  }),
                ],
              ),

              const SizedBox(height: DarYSpacing.lg),

              Text(
                l10n.status,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DarYSpacing.sm),
              Wrap(
                spacing: DarYSpacing.sm,
                children: [
                  ChoiceChip(
                    label: Text(l10n.statusUnderConstruction),
                    selected: _selectedStatus == CompoundStatus.underConstruction,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedStatus = selected ? CompoundStatus.underConstruction : null;
                      });
                    },
                  ),
                  ChoiceChip(
                    label: Text(l10n.statusCompleted),
                    selected: _selectedStatus == CompoundStatus.completed,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedStatus = selected ? CompoundStatus.completed : null;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.xl),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _loadCompounds();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DarYAdvancedColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: DarYSpacing.md),
                  ),
                  child: Text(l10n.apply),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceChip(void Function(void Function()) setModalState, String label, bool selected, VoidCallback onSelected) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }

  Widget _buildNumericFilterChip(void Function(void Function()) setModalState, String label, bool selected, VoidCallback onSelected) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: Text(l10n.compoundsTitle),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showFilters,
            tooltip: l10n.filters,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(DarYSpacing.md),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: l10n.compoundsSearchHint,
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(DarYRadius.lg),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _hasError
                    ? _buildErrorState(l10n)
                    : _compounds.isEmpty
                        ? _buildEmptyState(l10n)
                        : RefreshIndicator(
                            onRefresh: () => _loadCompounds(reset: true),
                            child: ListView.builder(
                              controller: _scrollController,
                              physics: const ClampingScrollPhysics(),
                              cacheExtent: 500,
                              padding: const EdgeInsets.fromLTRB(
                                DarYSpacing.md,
                                DarYSpacing.sm,
                                DarYSpacing.md,
                                DarYSpacing.lg,
                              ),
                              itemCount: _compounds.length + (_isLoadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == _compounds.length) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(DarYSpacing.md),
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                final compound = _compounds[index];
                                return RepaintBoundary(
                                  key: ValueKey('compound_${compound.id}'),
                                  child: _CompoundCard(compound: compound),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.apartment_outlined, size: 80, color: DarYAdvancedColors.textTertiary),
          const SizedBox(height: DarYSpacing.md),
          Text(
            l10n.noCompounds,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: DarYSpacing.sm),
          Text(
            l10n.tryChangingFilters,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: DarYAdvancedColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 80, color: DarYAdvancedColors.error),
          const SizedBox(height: DarYSpacing.md),
          Text(
            l10n.errorOccurred,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: DarYSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => _loadCompounds(reset: true),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _CompoundCard extends StatelessWidget {
  const _CompoundCard({required this.compound});

  final Compound compound;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () => context.push('/agencies/compounds/${compound.id}'),
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.only(bottom: DarYSpacing.md),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DarYRadius.xl)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // صورة المجمع
            if (compound.coverImage != null)
              CachedNetworkImage(
                imageUrl: compound.coverImage!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                memCacheWidth: 720,
                memCacheHeight: 400,
                placeholder: (context, url) => Container(
                  height: 200,
                  color: DarYAdvancedColors.greyLight,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 200,
                  color: DarYAdvancedColors.primary.withOpacity(0.2),
                  child: const Center(
                    child: Icon(Icons.apartment_rounded, size: 64, color: DarYAdvancedColors.primary),
                  ),
                ),
              )
            else
              Container(
                height: 200,
                color: DarYAdvancedColors.primary.withOpacity(0.2),
                child: const Center(
                  child: Icon(Icons.apartment_rounded, size: 64, color: DarYAdvancedColors.primary),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(DarYSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // الموقع والحالة
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 16, color: DarYAdvancedColors.primary.withOpacity(0.8)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${compound.city ?? l10n.cityUnknown}${compound.areaName != null ? " • ${compound.areaName}" : ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: compound.status == CompoundStatus.completed
                              ? DarYAdvancedColors.success
                              : DarYAdvancedColors.warning,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          compound.status == CompoundStatus.completed
                              ? l10n.statusCompleted
                              : l10n.statusUnderConstruction,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: DarYSpacing.sm),
                  
                  // اسم المجمع
                  Text(
                    compound.nameAr.isNotEmpty ? compound.nameAr : compound.nameEn,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // الوصف
                  if (compound.description != null) ...[
                    const SizedBox(height: DarYSpacing.xs),
                    Text(
                      compound.description!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: DarYAdvancedColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  const SizedBox(height: DarYSpacing.md),
                  
                  // السعر الابتدائي
                  if (compound.startingPrice != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: DarYAdvancedColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(DarYRadius.md),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.payments_outlined, size: 18, color: DarYAdvancedColors.primary),
                          const SizedBox(width: 6),
                          Text(
                            'يبدأ من ${_formatPrice(compound.startingPrice!)} ${compound.currency ?? 'IQD'}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: DarYAdvancedColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: DarYSpacing.md),
                  
                  // معلومات الغرف والمساحات
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (compound.minBedrooms != null)
                        _InfoChip(
                          icon: Icons.king_bed_rounded,
                          label: '${compound.minBedrooms}-${compound.maxBedrooms ?? compound.minBedrooms} غرف',
                        ),
                      if (compound.minArea != null)
                        _InfoChip(
                          icon: Icons.square_foot,
                          label: '${compound.minArea?.toInt()}-${compound.maxArea?.toInt() ?? compound.minArea?.toInt()} م²',
                        ),
                    ],
                  ),

                  // عدد الوحدات والفئات
                  if (compound.units.isNotEmpty) ...[
                    const SizedBox(height: DarYSpacing.sm),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: DarYAdvancedColors.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(DarYRadius.sm),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.home_outlined, size: 14, color: DarYAdvancedColors.accent),
                              const SizedBox(width: 4),
                              Text(
                                '${compound.units.length} وحدة',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: DarYAdvancedColors.accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ..._buildCategoryBadges(compound.units, context),
                      ],
                    ),
                  ],

                  // خطط الدفع
                  if (compound.paymentPlans.isNotEmpty) ...[
                    const SizedBox(height: DarYSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: DarYAdvancedColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(DarYRadius.sm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.credit_card, size: 14, color: DarYAdvancedColors.success),
                          const SizedBox(width: 4),
                          Text(
                            '${compound.paymentPlans.length} خطط دفع متاحة',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: DarYAdvancedColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  // التسليم
                  if (compound.deliveryDate != null) ...[
                    const SizedBox(height: DarYSpacing.sm),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: DarYAdvancedColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'التسليم: ${_formatDate(compound.deliveryDate!)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: DarYAdvancedColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // المرافق مع أيقونات
                  if (compound.amenities.isNotEmpty) ...[
                    const SizedBox(height: DarYSpacing.sm),
                    const Divider(height: 1),
                    const SizedBox(height: DarYSpacing.sm),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: compound.amenities.take(4).map((amenity) {
                        final amenityIcon = _getAmenityIcon(amenity);
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                                size: 14,
                                color: DarYAdvancedColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                amenity,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: DarYAdvancedColors.textPrimary,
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
          ],
        ),
      ),
    );
  }

  String _formatPrice(num price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)} مليون';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)} ألف';
    }
    return price.toStringAsFixed(0);
  }

  String _formatDate(DateTime date) {
    final months = ['يناير', 'فبراير', 'مارس', 'إبريل', 'مايو', 'يونيو', 
                    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
    return '${months[date.month - 1]} ${date.year}';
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

  List<Widget> _buildCategoryBadges(List<Map<String, dynamic>> units, BuildContext context) {
    final categories = units
        .map((unit) => unit['category'] as String?)
        .where((cat) => cat != null)
        .toSet()
        .toList()
      ..sort();

    return categories.map((category) {
      Color categoryColor;
      switch (category) {
        case 'A':
          categoryColor = const Color(0xFFFFD700); // ذهبي
          break;
        case 'B':
          categoryColor = const Color(0xFFC0C0C0); // فضي
          break;
        case 'C':
          categoryColor = const Color(0xFFCD7F32); // برونزي
          break;
        default:
          categoryColor = DarYAdvancedColors.grey;
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: categoryColor.withOpacity(0.2),
          border: Border.all(color: categoryColor, width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'فئة $category',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: categoryColor.computeLuminance() > 0.5 
                ? Colors.black87 
                : categoryColor,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      );
    }).toList();
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.greyLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: DarYAdvancedColors.textSecondary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: DarYAdvancedColors.textSecondary,
                  ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
