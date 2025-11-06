import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../app/advanced_theme.dart';

/// ❤️ Favorites Screen
/// Displays saved/favorited properties

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المفضلة'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('حذف الكل - قريباً')),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(DarYSpacing.xl),
              decoration: BoxDecoration(
                color: DarYAdvancedColors.primaryLight.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 100,
                color: DarYAdvancedColors.primary.withOpacity(0.5),
              ),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            
            const SizedBox(height: DarYSpacing.xl),
            
            Text(
              'لا توجد عقارات مفضلة',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ).animate().fadeIn().slideY(begin: 0.2, end: 0),
            
            const SizedBox(height: DarYSpacing.sm),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.xxl),
              child: Text(
                'ابدأ بإضافة عقارات إلى المفضلة لتتمكن من الوصول إليها بسهولة',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: DarYAdvancedColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ).animate().fadeIn(delay: 100.ms),
            
            const SizedBox(height: DarYSpacing.xl),
            
            ElevatedButton.icon(
              onPressed: () => context.go('/home'),
              icon: const Icon(Icons.explore_rounded),
              label: const Text('استكشف العقارات'),
              style: ElevatedButton.styleFrom(
                backgroundColor: DarYAdvancedColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: DarYSpacing.xl,
                  vertical: DarYSpacing.md,
                ),
              ),
            ).animate().fadeIn(delay: 200.ms).scale(),
          ],
        ),
      ),
    );
  }
}

