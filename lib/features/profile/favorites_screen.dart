import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../l10n/app_localizations.dart';
import '../../app/advanced_theme.dart';
import '../../models/listing.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/property_repository.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/empty_error_states.dart';
import '../../core/utils/image_helper.dart';

/// ❤️ Favorites Screen
/// Display user's favorite properties from Firestore + Repository

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Listing> _favoriteListings = [];
  bool _isLoading = true;
  List<String> _previousFavoriteIds = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload favorites when the provider changes
    final favoritesProvider = Provider.of<FavoritesProvider?>(context);
    if (favoritesProvider != null) {
      final currentFavoriteIds = favoritesProvider.favorites;
      // Check if favorites list has changed
      if (!_listEquals(_previousFavoriteIds, currentFavoriteIds)) {
        _previousFavoriteIds = List.from(currentFavoriteIds);
        _loadFavorites();
      }
    }
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);

    try {
      final favoritesProvider = Provider.of<FavoritesProvider?>(context, listen: false);
      if (favoritesProvider == null) {
        setState(() => _isLoading = false);
        return;
      }

      final favoriteIds = favoritesProvider.favorites;
      if (favoriteIds.isEmpty) {
        setState(() {
          _favoriteListings = [];
          _isLoading = false;
        });
        return;
      }

      // Load properties from repository
      final repository = PropertyRepository();
      _favoriteListings = await repository.getPropertiesByIds(favoriteIds);

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error loading favorites: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final favoritesProvider = Provider.of<FavoritesProvider?>(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: Text(l10n.favorites),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_favoriteListings.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _showClearAllConfirmation(),
              tooltip: l10n.clearAll,
            ),
        ],
      ),
      body: _isLoading
          ? ListView.builder(
              physics: const ClampingScrollPhysics(), // Faster scrolling
              cacheExtent: 500, // Cache more for smoother scrolling
              padding: const EdgeInsets.all(DarYSpacing.md),
              itemCount: 3,
              itemBuilder: (context, index) => const Padding(
                padding: EdgeInsets.only(bottom: DarYSpacing.md),
                child: PropertyCardSkeleton(),
              ),
            )
          : _favoriteListings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.favorite_border_rounded,
                        size: 100,
                        color: DarYAdvancedColors.textTertiary,
                      ),
                      const SizedBox(height: DarYSpacing.lg),
                      Text(
                        l10n.noFavorites,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.sm),
                      Text(
                        l10n.startAddingFavorites,
                        style: const TextStyle(
                          color: DarYAdvancedColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.xl),
                      ElevatedButton.icon(
                        onPressed: () {
                          context.go('/');
                        },
                        icon: const Icon(Icons.search_rounded),
                        label: Text(l10n.browseProperties),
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
              : RefreshIndicator(
                  onRefresh: _loadFavorites,
                  child: ListView.builder(
                    physics: const ClampingScrollPhysics(), // Faster scrolling
                    cacheExtent: 500, // Cache more for smoother scrolling
                    padding: const EdgeInsets.all(DarYSpacing.md),
                    itemCount: _favoriteListings.length,
                    itemBuilder: (context, index) {
                      final listing = _favoriteListings[index];
                      return RepaintBoundary(
                        key: ValueKey('favorite_${listing.id}'),
                        child: _buildFavoriteCard(listing, index, favoritesProvider),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildFavoriteCard(Listing listing, int index, FavoritesProvider? favoritesProvider) {
    final formatter = NumberFormat('#,###', 'ar');
    final theme = Theme.of(context);

    return Dismissible(
      key: Key(listing.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: DarYSpacing.lg),
        decoration: BoxDecoration(
          color: DarYAdvancedColors.error,
          borderRadius: BorderRadius.circular(DarYRadius.lg),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 32,
        ),
      ),
      onDismissed: (_) => _removeFavorite(listing, favoritesProvider),
      child: InkWell(
        onTap: () => context.push('/listing/${listing.id}'),
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        child: Container(
          margin: const EdgeInsets.only(bottom: DarYSpacing.md),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with favorite badge
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(DarYRadius.lg),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: listing.images.isNotEmpty
                          ? ImageHelper.getMediumQualityUrl(listing.images.first)
                          : 'https://via.placeholder.com/400x200',
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: DarYAdvancedColors.greyLight,
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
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
                  // Favorite Button
                  Positioned(
                    top: DarYSpacing.sm,
                    right: DarYSpacing.sm,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.favorite,
                          color: Colors.red,
                        ),
                        onPressed: () => _removeFavorite(listing, favoritesProvider),
                      ),
                    ),
                  ),
                  // Badges
                  if (listing.featured || listing.verified)
                    Positioned(
                      top: DarYSpacing.sm,
                      left: DarYSpacing.sm,
                      child: Wrap(
                        spacing: DarYSpacing.xs,
                        children: [
                          if (listing.featured)
                            _buildBadge('مميز', DarYAdvancedColors.accent),
                          if (listing.verified)
                            _buildBadge('موثق', Colors.blue),
                        ],
                      ),
                    ),
                ],
              ),

              // Details
              Padding(
                padding: const EdgeInsets.all(DarYSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: DarYSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: DarYAdvancedColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${listing.area ?? ''} - ${listing.city}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: DarYAdvancedColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: DarYAdvancedColors.primary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DarYSpacing.sm,
                            vertical: DarYSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: DarYAdvancedColors.accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(DarYRadius.sm),
                          ),
                          child: Text(
                            listing.type.displayName,
                            style: const TextStyle(
                              color: DarYAdvancedColors.accent,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DarYSpacing.sm),
                    // Property details
                    Row(
                      children: [
                        if (listing.bedrooms != null && listing.bedrooms! > 0)
                          _buildDetailChip(
                            Icons.bed_rounded,
                            '${listing.bedrooms}',
                          ),
                        if (listing.bathrooms != null && listing.bathrooms! > 0)
                          _buildDetailChip(
                            Icons.bathtub_rounded,
                            '${listing.bathrooms}',
                          ),
                        if (listing.areaSize != null && listing.areaSize! > 0)
                          _buildDetailChip(
                            Icons.square_foot_rounded,
                            '${listing.areaSize!.toStringAsFixed(0)} م²',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.sm,
        vertical: DarYSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        borderRadius: BorderRadius.circular(DarYRadius.sm),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(left: DarYSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.sm,
        vertical: DarYSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.greyLight,
        borderRadius: BorderRadius.circular(DarYRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: DarYAdvancedColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: DarYAdvancedColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _removeFavorite(Listing listing, FavoritesProvider? favoritesProvider) async {
    if (favoritesProvider == null) return;

    // Remove from state immediately
    setState(() {
      _favoriteListings.remove(listing);
    });

    try {
      await favoritesProvider.removeFromFavorites(listing.id);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.removedFromFavorites}: "${listing.title}"'),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              await favoritesProvider.addToFavorites(listing.id);
              _loadFavorites();
            },
          ),
        ),
      );
    } catch (e) {
      // Revert on error
      setState(() {
        _favoriteListings.add(listing);
      });
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorOccurred)),
      );
    }
  }

  void _showClearAllConfirmation() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearAllFavorites),
        content: Text(l10n.clearAllFavoritesConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final favoritesProvider = Provider.of<FavoritesProvider?>(context, listen: false);
              if (favoritesProvider != null) {
                await favoritesProvider.clearAll();
                _loadFavorites();
              }
              if (!mounted) return;
              final l10n2 = AppLocalizations.of(context)!;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n2.allFavoritesCleared)),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: DarYAdvancedColors.error,
            ),
            child: Text(l10n.clearAll),
          ),
        ],
      ),
    );
  }
}
