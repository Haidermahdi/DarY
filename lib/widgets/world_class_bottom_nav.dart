import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../l10n/app_localizations.dart';
import '../app/advanced_theme.dart';

/// 🧭 World-Class Bottom Navigation
/// Animated navigation bar with smooth transitions

class WorldClassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const WorldClassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      {'icon': Icons.home_rounded, 'tooltip': l10n.home},
      {'icon': Icons.business_rounded, 'tooltip': l10n.tabAgencies},
      {'icon': Icons.favorite_rounded, 'tooltip': l10n.favorites},
      {'icon': Icons.person_rounded, 'tooltip': l10n.profile},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DarYSpacing.xl,
            vertical: DarYSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = currentIndex == index;
              
              return Tooltip(
                message: item['tooltip'] as String,
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(DarYRadius.full),
                  child: Container(
                    padding: const EdgeInsets.all(DarYSpacing.md),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? DarYAdvancedColors.primary.withOpacity(0.12)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      color: isSelected
                          ? DarYAdvancedColors.primary
                          : DarYAdvancedColors.textSecondary,
                      size: 26,
                    ),
                  )
                      .animate(target: isSelected ? 1 : 0)
                      .scale(
                        begin: const Offset(1.0, 1.0),
                        end: const Offset(1.1, 1.1),
                        duration: 200.ms,
                        curve: Curves.easeOut,
                      ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

