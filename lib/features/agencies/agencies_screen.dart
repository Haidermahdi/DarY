import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../l10n/app_localizations.dart';
import '../../app/advanced_theme.dart';

/// 🏢 Agencies Hub Screen
/// Entry point to brokers and residential compounds sections
class AgenciesScreen extends StatelessWidget {
  const AgenciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('الشركات العقارية'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(DarYSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                padding: const EdgeInsets.all(DarYSpacing.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      DarYAdvancedColors.primary,
                      DarYAdvancedColors.primaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(DarYRadius.xl),
                  boxShadow: [
                    BoxShadow(
                      color: DarYAdvancedColors.primary.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'منصة الشركات العقارية',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0),
                    const SizedBox(height: DarYSpacing.sm),
                    Text(
                      'استكشف الوسطاء والمجمعات السكنية وأخبار العقارات',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.9),
                          ),
                    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1, end: 0),
                  ],
                ),
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Main Options Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: DarYSpacing.lg,
                crossAxisSpacing: DarYSpacing.lg,
                childAspectRatio: 0.75,
                children: [
                  _HubCard(
                    icon: Icons.person_pin_circle_rounded,
                    title: 'الوسطاء',
                    description: 'وسيطو العقارات المعتمدون',
                    gradientColors: const [
                      Color(0xFF4CAF50),
                      Color(0xFF2E7D32),
                    ],
                    onTap: () => context.push('/agencies/brokers'),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),
                  _HubCard(
                    icon: Icons.apartment_rounded,
                    title: 'المجمعات',
                    description: 'مشاريع سكنية',
                    gradientColors: const [
                      Color(0xFF42A5F5),
                      Color(0xFF1E88E5),
                    ],
                    onTap: () => context.push('/agencies/compounds'),
                  ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.1, end: 0),
                  _HubCard(
                    icon: Icons.trending_up_rounded,
                    title: 'بورصة العقار',
                    description: 'أخبار وتعليقات',
                    gradientColors: const [
                      Color(0xFFFF9800),
                      Color(0xFFF57C00),
                    ],
                    onTap: () => context.push('/agencies/market'),
                  ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0),
                  _HubCard(
                    icon: Icons.search_rounded,
                    title: 'اطلب عقارك',
                    description: 'ابحث عن عقارك المثالي',
                    gradientColors: const [
                      Color(0xFF9C27B0),
                      Color(0xFF7B1FA2),
                    ],
                    onTap: () => context.push('/agencies/request-property'),
                  ).animate().fadeIn(duration: 900.ms).slideY(begin: 0.1, end: 0),
                ],
              ),

              const SizedBox(height: DarYSpacing.xl),

              // Bottom Feature Section
              Container(
                padding: const EdgeInsets.all(DarYSpacing.lg),
                decoration: BoxDecoration(
                  color: DarYAdvancedColors.surface,
                  borderRadius: BorderRadius.circular(DarYRadius.xl),
                  border: Border.all(
                    color: DarYAdvancedColors.greyLight,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(DarYSpacing.md),
                          decoration: BoxDecoration(
                            color: DarYAdvancedColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(DarYRadius.md),
                          ),
                          child: const Icon(
                            Icons.star_rounded,
                            color: DarYAdvancedColors.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: DarYSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'مميزات المنصة',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: DarYAdvancedColors.textDark,
                                    ),
                              ),
                              const SizedBox(height: DarYSpacing.xs),
                              Text(
                                'منصة متكاملة لإدارة العقارات',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: DarYAdvancedColors.textSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DarYSpacing.lg),
                    const Row(
                      children: [
                        Expanded(
                          child: _FeatureItem(
                            icon: Icons.verified_user,
                            label: 'معتمد',
                            color: DarYAdvancedColors.success,
                          ),
                        ),
                        Expanded(
                          child: _FeatureItem(
                            icon: Icons.support_agent,
                            label: 'دعم فني',
                            color: DarYAdvancedColors.primary,
                          ),
                        ),
                        Expanded(
                          child: _FeatureItem(
                            icon: Icons.update,
                            label: 'تحديثات',
                            color: DarYAdvancedColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 900.ms).slideY(begin: 0.1, end: 0),

              const SizedBox(height: DarYSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(DarYSpacing.md),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: DarYSpacing.sm),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: DarYAdvancedColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradientColors,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DarYRadius.xl),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(DarYRadius.xl),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DarYSpacing.md,
            vertical: DarYSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 40,
                color: Colors.white,
              ),
              const SizedBox(height: DarYSpacing.md),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: DarYSpacing.xs),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 10,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

