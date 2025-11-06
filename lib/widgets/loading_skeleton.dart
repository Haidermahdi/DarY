import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../app/advanced_theme.dart';

/// 💀 Loading Skeleton
/// Shimmer loading effect for better UX

class PropertyCardSkeleton extends StatelessWidget {
  const PropertyCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: DarYSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DarYRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image skeleton
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(DarYRadius.xl),
                ),
              ),
            ),
          ),
          
          // Details skeleton
          Padding(
            padding: const EdgeInsets.all(DarYSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badges
                Row(
                  children: [
                    _buildBadgeSkeleton(),
                    const SizedBox(width: DarYSpacing.xs),
                    _buildBadgeSkeleton(),
                  ],
                ),
                const SizedBox(height: DarYSpacing.sm),
                
                // Title
                _buildLineSkeleton(width: double.infinity, height: 20),
                const SizedBox(height: DarYSpacing.xs),
                _buildLineSkeleton(width: 150, height: 16),
                const SizedBox(height: DarYSpacing.sm),
                
                // Location
                _buildLineSkeleton(width: 120, height: 14),
                const SizedBox(height: DarYSpacing.md),
                
                // Price & Type
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLineSkeleton(width: 100, height: 24),
                    _buildLineSkeleton(width: 60, height: 20),
                  ],
                ),
                const SizedBox(height: DarYSpacing.md),
                
                // Details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildLineSkeleton(width: 50, height: 14),
                    _buildLineSkeleton(width: 50, height: 14),
                    _buildLineSkeleton(width: 50, height: 14),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineSkeleton({required double width, required double height}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildBadgeSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 60,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class LoadingSkeletonList extends StatelessWidget {
  final int count;

  const LoadingSkeletonList({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => const PropertyCardSkeleton(),
          childCount: count,
        ),
      ),
    );
  }
}

