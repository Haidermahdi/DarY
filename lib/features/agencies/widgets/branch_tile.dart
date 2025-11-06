import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/advanced_theme.dart';
import '../../../models/agency.dart';

/// 🏢 Branch Tile Widget
/// Displays branch information
class BranchTile extends StatelessWidget {
  final Branch branch;
  final int index;

  const BranchTile({
    super.key,
    required this.branch,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      margin: const EdgeInsets.only(bottom: DarYSpacing.sm),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(DarYRadius.md),
        border: Border.all(
          color: DarYAdvancedColors.greyLight,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DarYSpacing.md),
        child: Row(
          children: [
            // Branch number
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: DarYAdvancedColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: DarYAdvancedColors.primary,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: DarYSpacing.md),
            
            // Branch info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // City
                  Row(
                    children: [
                      const Icon(
                        Icons.location_city,
                        size: 16,
                        color: DarYAdvancedColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        branch.city,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Address
                  Row(
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 14,
                        color: DarYAdvancedColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          branch.address,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: DarYAdvancedColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Phone
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 14,
                        color: DarYAdvancedColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        branch.phone,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: DarYAdvancedColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Call button
            IconButton(
              icon: const Icon(
                Icons.phone,
                color: DarYAdvancedColors.success,
              ),
              onPressed: () => _launchPhone(branch.phone),
              tooltip: isRtl ? 'اتصال' : 'Call',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

