import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/theme.dart';

class AnimatedBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AnimatedBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 6,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              icon: Icons.home_rounded,
              label: 'عقارات',
              index: 0,
              theme: theme,
            ),
            _buildNavItem(
              icon: Icons.search_rounded,
              label: 'طلبات',
              index: 1,
              theme: theme,
            ),
            _buildNavItem(
              icon: Icons.chat_bubble_rounded,
              label: 'محادثات',
              index: 2,
              theme: theme,
            ),
            _buildNavItem(
              icon: Icons.person_rounded,
              label: 'حسابي',
              index: 3,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required ThemeData theme,
  }) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.all(isSelected ? 8 : 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? DarYColors.primary.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? DarYColors.primary : DarYColors.grey,
                  size: isSelected ? 28 : 24,
                ),
              )
                  .animate(target: isSelected ? 1 : 0)
                  .scale(
                    duration: 200.ms,
                    curve: Curves.elasticOut,
                  )
                  .shake(hz: 2, curve: Curves.easeInOutCubic),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: theme.textTheme.bodySmall!.copyWith(
                  color: isSelected ? DarYColors.primary : DarYColors.grey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: isSelected ? 12 : 11,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

