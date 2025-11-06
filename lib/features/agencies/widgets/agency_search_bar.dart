import 'dart:async';
import 'package:flutter/material.dart';
import '../../../app/advanced_theme.dart';

/// 🔍 Agency Search Bar Widget
/// Search bar with debounce for agencies
class AgencySearchBar extends StatefulWidget {
  final String? initialQuery;
  final Function(String) onSearch;
  final String hintTextAr;
  final String hintTextEn;
  final Duration debounceDuration;

  const AgencySearchBar({
    super.key,
    this.initialQuery,
    required this.onSearch,
    this.hintTextAr = 'ابحث عن شركة أو وسيط...',
    this.hintTextEn = 'Search for agency or agent...',
    this.debounceDuration = const Duration(milliseconds: 300),
  });

  @override
  State<AgencySearchBar> createState() => _AgencySearchBarState();
}

class _AgencySearchBarState extends State<AgencySearchBar> {
  late TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(widget.debounceDuration, () {
      widget.onSearch(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        onChanged: _onSearchChanged,
        style: theme.textTheme.bodyLarge,
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        decoration: InputDecoration(
          hintText: isRtl ? widget.hintTextAr : widget.hintTextEn,
          hintStyle: const TextStyle(
            color: DarYAdvancedColors.textTertiary,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: DarYAdvancedColors.primary,
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.clear_rounded,
                    color: DarYAdvancedColors.textSecondary,
                  ),
                  onPressed: () {
                    _controller.clear();
                    widget.onSearch('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: DarYSpacing.md,
            vertical: DarYSpacing.md,
          ),
        ),
      ),
    );
  }
}

