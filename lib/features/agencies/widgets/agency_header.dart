import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../l10n/app_localizations.dart';
import '../../../app/advanced_theme.dart';
import '../../../models/agency.dart';

/// 🏢 Agency Header Widget
/// Beautiful header for agency profile
class AgencyHeader extends StatelessWidget {
  final Agency agency;

  const AgencyHeader({
    super.key,
    required this.agency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final displayName = isRtl ? agency.nameAr : agency.nameEn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner with overlapping logo
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Banner
            _buildBanner(),
            
            // Logo (overlapping)
            Positioned(
              bottom: -40,
              right: isRtl ? DarYSpacing.lg : null,
              left: !isRtl ? DarYSpacing.lg : null,
              child: _buildLogo(),
            ),
          ],
        ),
        
        const SizedBox(height: 50),
        
        // Info
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name and verified
              Row(
                children: [
                  Expanded(
                    child: Text(
                      displayName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (agency.verified)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: DarYAdvancedColors.info.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(DarYRadius.sm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified,
                            size: 16,
                            color: DarYAdvancedColors.info,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.verified,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: DarYAdvancedColors.info,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: DarYSpacing.xs),
              
              // Type
              Text(
                isRtl ? agency.type.displayNameAr : agency.type.displayNameEn,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: DarYAdvancedColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: DarYSpacing.xs),
              
              // City
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 16,
                    color: DarYAdvancedColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    agency.city,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: DarYAdvancedColors.textSecondary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: DarYSpacing.md),
              
              // Contact buttons
              _buildContactButtons(context, isRtl),
              
              const SizedBox(height: DarYSpacing.md),
              
              // Stats
              _buildStats(context, theme, isRtl),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBanner() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            DarYAdvancedColors.primary,
            DarYAdvancedColors.primary.withOpacity(0.8),
          ],
        ),
      ),
      child: agency.bannerUrl != null
          ? CachedNetworkImage(
              imageUrl: agency.bannerUrl!,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => Container(
                color: DarYAdvancedColors.primary,
              ),
            )
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    DarYAdvancedColors.primary,
                    DarYAdvancedColors.accent,
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: agency.logoUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => const Center(
            child: Icon(
              Icons.business,
              color: DarYAdvancedColors.grey,
              size: 40,
            ),
          ),
          errorWidget: (context, url, error) => const Center(
            child: Icon(
              Icons.business,
              color: DarYAdvancedColors.grey,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactButtons(BuildContext context, bool isRtl) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: DarYSpacing.sm,
      runSpacing: DarYSpacing.sm,
      children: [
        // Call
        if (agency.phones.isNotEmpty)
          _buildContactButton(
            icon: Icons.phone,
            label: l10n.call,
            color: DarYAdvancedColors.success,
            onTap: () => _launchUrl('tel:${agency.phones.first}'),
          ),
        
        // WhatsApp
        if (agency.whatsapp != null)
          _buildContactButton(
            icon: Icons.chat,
            label: l10n.whatsapp,
            color: const Color(0xFF25D366),
            onTap: () => _launchUrl('https://wa.me/${agency.whatsapp!.replaceAll(RegExp(r'[^\d+]'), '')}'),
          ),
        
        // Email
        if (agency.email != null)
          _buildContactButton(
            icon: Icons.email,
            label: l10n.emailContact,
            color: DarYAdvancedColors.info,
            onTap: () => _launchUrl('mailto:${agency.email}'),
          ),
        
        // Website
        if (agency.website != null)
          _buildContactButton(
            icon: Icons.language,
            label: l10n.website,
            color: DarYAdvancedColors.accent,
            onTap: () => _launchUrl(agency.website!),
          ),
      ],
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(DarYRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DarYRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DarYSpacing.md,
            vertical: DarYSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats(BuildContext context, ThemeData theme, bool isRtl) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: DarYSpacing.sm,
      runSpacing: DarYSpacing.sm,
      children: [
        SizedBox(
          width: (MediaQuery.of(context).size.width - (DarYSpacing.lg * 2) - DarYSpacing.sm) / 2,
          child: _buildStatItem(
            icon: Icons.home_work,
            value: '${agency.listingsCount}',
            label: l10n.listings,
            theme: theme,
          ),
        ),
        if (agency.branches.isNotEmpty)
          SizedBox(
            width: (MediaQuery.of(context).size.width - (DarYSpacing.lg * 2) - DarYSpacing.sm) / 2,
            child: _buildStatItem(
              icon: Icons.business,
              value: '${agency.branches.length}',
              label: l10n.branches,
              theme: theme,
            ),
          ),
        if (agency.rating != null)
          SizedBox(
            width: (MediaQuery.of(context).size.width - (DarYSpacing.lg * 2) - DarYSpacing.sm) / 2,
            child: _buildStatItem(
              icon: Icons.star,
              value: agency.rating!.toStringAsFixed(1),
              label: l10n.rating,
              theme: theme,
            ),
          ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(DarYSpacing.md),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(DarYRadius.md),
      ),
      child: Column(
        children: [
          Icon(icon, color: DarYAdvancedColors.primary, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: DarYAdvancedColors.primary,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: DarYAdvancedColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

