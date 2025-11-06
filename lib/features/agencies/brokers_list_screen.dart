import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../l10n/app_localizations.dart';
import '../../app/advanced_theme.dart';
import '../../models/agency.dart';
import '../../services/agency_service.dart';
import 'widgets/agency_card.dart';
import 'widgets/agency_search_bar.dart';

/// 🧑‍💼 Brokers List Screen
/// Shows all brokers/agents with search and filters
class BrokersListScreen extends StatefulWidget {
  const BrokersListScreen({super.key});

  @override
  State<BrokersListScreen> createState() => _BrokersListScreenState();
}

class _BrokersListScreenState extends State<BrokersListScreen> {
  final AgencyService _agencyService = AgencyService();

  List<Agency> _agencies = [];
  List<Agency> _filteredAgencies = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _selectedCity;
  AgencyType? _selectedType;
  bool? _verifiedOnly;
  List<String> _cities = [];

  @override
  void initState() {
    super.initState();
    _loadAgencies();
    _loadCities();
  }

  Future<void> _loadAgencies() async {
    setState(() => _isLoading = true);

    try {
      final agencies = await _agencyService.getAgencies(limit: 100);
      setState(() {
        _agencies = agencies;
        _filteredAgencies = agencies;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading agencies: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCities() async {
    try {
      final cities = await _agencyService.getCities();
      setState(() {
        _cities = cities;
      });
    } catch (e) {
      debugPrint('Error loading cities: $e');
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void _applyFilters() {
    var filtered = _agencies;

    // Search
    if (_searchQuery.isNotEmpty) {
      final searchLower = _searchQuery.toLowerCase();
      filtered = filtered.where((agency) {
        return agency.nameAr.toLowerCase().contains(searchLower) ||
            agency.nameEn.toLowerCase().contains(searchLower) ||
            agency.city.toLowerCase().contains(searchLower) ||
            agency.keywords.any((k) => k.contains(searchLower));
      }).toList();
    }

    // City filter
    if (_selectedCity != null) {
      filtered = filtered.where((a) => a.city == _selectedCity).toList();
    }

    // Type filter
    if (_selectedType != null) {
      filtered = filtered.where((a) => a.type == _selectedType).toList();
    }

    // Verified filter
    if (_verifiedOnly == true) {
      filtered = filtered.where((a) => a.verified).toList();
    }

    setState(() {
      _filteredAgencies = filtered;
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
          padding: const EdgeInsets.all(DarYSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.brokerFilters,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _selectedCity = null;
                        _selectedType = null;
                        _verifiedOnly = null;
                      });
                      setState(() {
                        _selectedCity = null;
                        _selectedType = null;
                        _verifiedOnly = null;
                        _applyFilters();
                      });
                    },
                    child: Text(l10n.reset),
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.md),

              // City filter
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
                  ..._cities.map((city) => FilterChip(
                        label: Text(city),
                        selected: _selectedCity == city,
                        onSelected: (selected) {
                          setModalState(() {
                            _selectedCity = selected ? city : null;
                          });
                        },
                      )),
                ],
              ),

              const SizedBox(height: DarYSpacing.lg),

              // Type filter
              Text(
                l10n.agencyType,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DarYSpacing.sm),
              Wrap(
                spacing: DarYSpacing.sm,
                runSpacing: DarYSpacing.sm,
                children: [
                  FilterChip(
                    label: Text(l10n.agency),
                    selected: _selectedType == AgencyType.agency,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedType = selected ? AgencyType.agency : null;
                      });
                    },
                  ),
                  FilterChip(
                    label: Text(l10n.agent),
                    selected: _selectedType == AgencyType.agent,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedType = selected ? AgencyType.agent : null;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: DarYSpacing.lg),

              // Verified filter
              CheckboxListTile(
                title: Text(l10n.verifiedOnly),
                value: _verifiedOnly ?? false,
                onChanged: (value) {
                  setModalState(() {
                    _verifiedOnly = value;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),

              const SizedBox(height: DarYSpacing.lg),

              // Apply button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _applyFilters();
                    });
                    Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: Text(l10n.brokersTitle),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _selectedCity != null ||
                  _selectedType != null ||
                  _verifiedOnly == true,
              child: const Icon(Icons.filter_list),
            ),
            onPressed: _showFilters,
            tooltip: l10n.filters,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: theme.cardColor,
            padding: const EdgeInsets.all(DarYSpacing.md),
            child: AgencySearchBar(
              onSearch: _onSearch,
            ),
          ),

          // Results count
          if (!_isLoading) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: DarYSpacing.md,
                vertical: DarYSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(
                    '${l10n.results}: ${_filteredAgencies.length}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: DarYAdvancedColors.textSecondary,
                    ),
                  ),
                  if (_selectedCity != null ||
                      _selectedType != null ||
                      _verifiedOnly == true) ...[
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _selectedCity = null;
                          _selectedType = null;
                          _verifiedOnly = null;
                          _applyFilters();
                        });
                      },
                      icon: const Icon(Icons.clear, size: 16),
                      label: Text(l10n.clearFilters),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // List
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _filteredAgencies.isEmpty
                    ? _buildEmptyState()
                    : _buildAgenciesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      physics: const ClampingScrollPhysics(), // Faster scrolling
      cacheExtent: 500, // Cache more for smoother scrolling
      padding: const EdgeInsets.all(DarYSpacing.md),
      itemCount: 6,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: DarYSpacing.md),
        height: 100,
        decoration: BoxDecoration(
          color: DarYAdvancedColors.greyLight,
          borderRadius: BorderRadius.circular(DarYRadius.lg),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.person_outline,
            size: 80,
            color: DarYAdvancedColors.textTertiary,
          ),
          const SizedBox(height: DarYSpacing.md),
          Text(
            l10n.noBrokers,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: DarYSpacing.sm),
          Text(
            l10n.tryChangingFilters,
            style: const TextStyle(
              color: DarYAdvancedColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgenciesList() {
    return RefreshIndicator(
      onRefresh: _loadAgencies,
      child: ListView.builder(
        physics: const ClampingScrollPhysics(), // Faster scrolling
        cacheExtent: 500, // Cache more for smoother scrolling
        padding: const EdgeInsets.all(DarYSpacing.md),
        itemCount: _filteredAgencies.length,
        itemBuilder: (context, index) {
          final agency = _filteredAgencies[index];
          return RepaintBoundary(
            key: ValueKey('agency_${agency.id}'),
            child: AgencyCard(
              agency: agency,
              onTap: () => context.push('/agencies/${agency.id}'),
            ),
          );
        },
      ),
    );
  }
}
