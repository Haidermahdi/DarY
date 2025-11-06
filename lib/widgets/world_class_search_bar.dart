import 'dart:ui';
import 'package:flutter/material.dart';
import '../app/advanced_theme.dart';

/// 🔍 World-Class Search Bar
/// Glassmorphism design with search and filter icons

class WorldClassSearchBar extends StatefulWidget {
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;

  const WorldClassSearchBar({
    super.key,
    this.onTap,
    this.onFilterTap,
    this.onChanged,
  });

  @override
  State<WorldClassSearchBar> createState() => _WorldClassSearchBarState();
}

class _WorldClassSearchBarState extends State<WorldClassSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DarYRadius.xxl),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DarYSpacing.lg,
              vertical: DarYSpacing.md,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(DarYRadius.xxl),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Filter Icon
                GestureDetector(
                  onTap: widget.onFilterTap ?? widget.onTap,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: DarYAdvancedColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: DarYAdvancedColors.primary,
                      size: 20,
                    ),
                  ),
                ),
                
                const SizedBox(width: DarYSpacing.md),
                
                // Search TextField
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: widget.onChanged,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن بيت أحلامك في البصرة...',
                      hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: DarYAdvancedColors.textTertiary,
                          ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                
                // Location Icon
                const Icon(
                  Icons.location_on_rounded,
                  color: DarYAdvancedColors.primary,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

