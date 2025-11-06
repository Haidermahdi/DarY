import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../app/advanced_theme.dart';
import '../../../models/agency.dart';

/// 🏢 Agency Card Widget
/// Beautiful card for displaying agency/agent information
class AgencyCard extends StatelessWidget {
  final Agency agency;
  final VoidCallback onTap;

  const AgencyCard({
    super.key,
    required this.agency,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final displayName = isRtl ? agency.nameAr : agency.nameEn;

    return RepaintBoundary(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        child: Container(
          margin: const EdgeInsets.only(bottom: DarYSpacing.md),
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
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DarYSpacing.md,
              vertical: DarYSpacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                _buildLogo(),
                const SizedBox(width: DarYSpacing.sm),
                
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name with verified badge
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (agency.verified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 16,
                              color: DarYAdvancedColors.info,
                            ),
                          ],
                        ],
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: DarYAdvancedColors.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(DarYRadius.sm),
                        ),
                        child: Text(
                          isRtl ? agency.type.displayNameAr : agency.type.displayNameEn,
                          style: const TextStyle(
                            fontSize: 10,
                            color: DarYAdvancedColors.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // City
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: DarYAdvancedColors.textSecondary,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              agency.city,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: DarYAdvancedColors.textSecondary,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 4),
                      
                      // Stats
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          _buildStatChip(
                            Icons.home_work_outlined,
                            '${agency.listingsCount}',
                            isRtl ? 'عقار' : 'listings',
                          ),
                          if (agency.branches.isNotEmpty)
                            _buildStatChip(
                              Icons.business_outlined,
                              '${agency.branches.length}',
                              isRtl ? 'فرع' : 'branches',
                            ),
                          if (agency.rating != null)
                            _buildStatChip(
                              Icons.star,
                              agency.rating!.toStringAsFixed(1),
                              '',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 4),
                
                // Arrow
                Icon(
                  isRtl ? Icons.chevron_left : Icons.chevron_right,
                  color: DarYAdvancedColors.textTertiary,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildLogo() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: DarYAdvancedColors.greyLight,
        borderRadius: BorderRadius.circular(DarYRadius.md),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DarYRadius.md),
        child: CachedNetworkImage(
          imageUrl: agency.logoUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => const Center(
            child: Icon(
              Icons.business,
              color: DarYAdvancedColors.grey,
              size: 28,
            ),
          ),
          errorWidget: (context, url, error) => const Center(
            child: Icon(
              Icons.business,
              color: DarYAdvancedColors.grey,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 12,
          color: DarYAdvancedColors.primary,
        ),
        const SizedBox(width: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: DarYAdvancedColors.textPrimary,
          ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: DarYAdvancedColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}

