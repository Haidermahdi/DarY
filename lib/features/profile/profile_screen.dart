import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/advanced_theme.dart';
import '../../providers/auth_provider.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/theme_controller.dart';
import '../../l10n/app_localizations.dart';

/// 👤 Complete Profile Screen
/// All profile features working with auth integration

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);
    // Localizations might be null during initialization
    final localizations = AppLocalizations.of(context);

    if (authProvider.isLoading) {
      return const Scaffold(
        backgroundColor: DarYAdvancedColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!authProvider.isLoggedIn) {
      return Scaffold(
        backgroundColor: DarYAdvancedColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 100,
                color: DarYAdvancedColors.textTertiary,
              ),
              const SizedBox(height: DarYSpacing.lg),
              Text(
                'غير مسجل دخول',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: DarYSpacing.sm),
              Text(
                'يرجى تسجيل الدخول للوصول إلى الملف الشخصي',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: DarYAdvancedColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: DarYSpacing.xl),
              ElevatedButton.icon(
                onPressed: () {
                  context.go('/auth/login');
                },
                icon: const Icon(Icons.login),
                label: const Text('تسجيل الدخول'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DarYAdvancedColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DarYSpacing.xl,
                    vertical: DarYSpacing.md,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      body: CustomScrollView(
        slivers: [
          // Profile Header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: DarYAdvancedColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      DarYAdvancedColors.primary,
                      DarYAdvancedColors.primary.withOpacity(0.8),
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20), // Reduced from 60
                      // Avatar
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white,
                              backgroundImage: authProvider.userPhoto != null
                                  ? CachedNetworkImageProvider(
                                      authProvider.userPhoto!)
                                  : null,
                              child: authProvider.userPhoto == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: DarYAdvancedColors.primary,
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: DarYAdvancedColors.success,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DarYSpacing.md + 4),
                      // Name
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          authProvider.userName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.xs),
                      // Email
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          authProvider.userEmail,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: DarYSpacing.sm),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Profile Options
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(DarYSpacing.md),
              child: Column(
                children: [
                  // Account Section
                  _buildSectionTitle(context, 'الحساب'),
                  const SizedBox(height: DarYSpacing.sm),
                  _buildProfileCard(
                    context,
                    [
                      _buildProfileOption(
                        context,
                        icon: Icons.edit_outlined,
                        title: 'تعديل الملف الشخصي',
                        subtitle: 'تحديث معلوماتك الشخصية',
                        onTap: () => context.push('/profile/edit'),
                      ),
                      const Divider(height: 1),
                      _buildProfileOption(
                        context,
                        icon: Icons.home_work_outlined,
                        title: 'عقاراتي',
                        subtitle: 'إدارة العقارات الخاصة بك',
                        onTap: () => context.push('/profile/my-properties'),
                      ),
                      const Divider(height: 1),
                      _buildProfileOption(
                        context,
                        icon: Icons.favorite_outline,
                        title: 'المفضلة',
                        subtitle: 'العقارات التي حفظتها',
                        onTap: () => context.push('/profile/favorites'),
                      ),
                      const Divider(height: 1),
                      _buildProfileOption(
                        context,
                        icon: Icons.chat_bubble_outline,
                        title: 'محادثاتي',
                        subtitle: 'تواصل مع أصحاب العقارات',
                        onTap: () => context.push('/profile/my-chats'),
                      ),
                      const Divider(height: 1),
                      _buildProfileOption(
                        context,
                        icon: Icons.card_membership,
                        title: 'الباقات والاشتراكات',
                        subtitle: 'اختر خطتك المناسبة',
                        onTap: () => context.push('/plans'),
                      ),
                    ],
                  ),

                  const SizedBox(height: DarYSpacing.lg),

                  // Settings Section
                  _buildSectionTitle(context, 'الإعدادات'),
                  const SizedBox(height: DarYSpacing.sm),
                  _buildProfileCard(
                    context,
                    [
                      _buildLanguageOption(context),
                      const Divider(height: 1),
                      _buildThemeOption(context),
                      const Divider(height: 1),
                      _buildProfileOption(
                        context,
                        icon: Icons.settings_outlined,
                        title: 'الإعدادات المتقدمة',
                        subtitle: 'إشعارات، خصوصية، وأكثر',
                        onTap: () => context.push('/profile/settings'),
                      ),
                      const Divider(height: 1),
                      _buildProfileOption(
                        context,
                        icon: Icons.info_outline,
                        title: 'حول داري',
                        subtitle: 'معلومات التطبيق والإصدار',
                        onTap: () => _showAboutDialog(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: DarYSpacing.lg),

                  // Logout
                  _buildProfileCard(
                    context,
                    [
                      _buildProfileOption(
                        context,
                        icon: Icons.logout,
                        title: 'تسجيل الخروج',
                        subtitle: 'الخروج من الحساب',
                        textColor: DarYAdvancedColors.error,
                        onTap: () => _showLogoutDialog(context, authProvider),
                      ),
                    ],
                  ),

                  const SizedBox(height: DarYSpacing.xxl),

                  // App Version
                  Text(
                    'داري | DarY v2.0.0',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: DarYAdvancedColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: DarYSpacing.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.sm),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: DarYAdvancedColors.textPrimary,
              ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildProfileOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    final theme = Theme.of(context);
    final color = textColor ?? DarYAdvancedColors.textPrimary;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.lg,
        vertical: DarYSpacing.xs,
      ),
      leading: Container(
        padding: const EdgeInsets.all(DarYSpacing.sm),
        decoration: BoxDecoration(
          color: (textColor ?? DarYAdvancedColors.primary).withOpacity(0.1),
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: DarYAdvancedColors.textSecondary,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: DarYAdvancedColors.textTertiary,
      ),
      onTap: onTap,
    );
  }

  Widget _buildLanguageOption(BuildContext context) {
    final localeController = Provider.of<LocaleController>(context);
    final theme = Theme.of(context);
    final isArabic = localeController.locale.languageCode == 'ar';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.lg,
        vertical: DarYSpacing.xs,
      ),
      leading: Container(
        padding: const EdgeInsets.all(DarYSpacing.sm),
        decoration: BoxDecoration(
          color: DarYAdvancedColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        child: const Icon(
          Icons.language,
          color: DarYAdvancedColors.primary,
          size: 24,
        ),
      ),
      title: Text(
        'اللغة',
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        isArabic ? 'العربية' : 'English',
        style: theme.textTheme.bodySmall?.copyWith(
          color: DarYAdvancedColors.textSecondary,
        ),
      ),
      trailing: Switch(
        value: !isArabic,
        onChanged: (value) {
          localeController.toggleLocale();
        },
        activeThumbColor: DarYAdvancedColors.primary,
      ),
    );
  }

  Widget _buildThemeOption(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);
    final theme = Theme.of(context);
    final isDark = themeController.themeMode == ThemeMode.dark;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.lg,
        vertical: DarYSpacing.xs,
      ),
      leading: Container(
        padding: const EdgeInsets.all(DarYSpacing.sm),
        decoration: BoxDecoration(
          color: DarYAdvancedColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        child: Icon(
          isDark ? Icons.dark_mode : Icons.light_mode,
          color: DarYAdvancedColors.primary,
          size: 24,
        ),
      ),
      title: Text(
        'المظهر',
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        isDark ? 'داكن' : 'فاتح',
        style: theme.textTheme.bodySmall?.copyWith(
          color: DarYAdvancedColors.textSecondary,
        ),
      ),
      trailing: Switch(
        value: isDark,
        onChanged: (value) {
          themeController.setThemeMode(
            value ? ThemeMode.dark : ThemeMode.light,
          );
        },
        activeThumbColor: DarYAdvancedColors.primary,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Logout
              await authProvider.logout();
              
              if (context.mounted) {
                // Navigate to login screen
                context.go('/auth/login');
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ تم تسجيل الخروج بنجاح'),
                    duration: Duration(seconds: 2),
                    backgroundColor: DarYAdvancedColors.success,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: DarYAdvancedColors.error,
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: DarYAdvancedColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.home_rounded,
                color: DarYAdvancedColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: DarYSpacing.md),
            const Text('داري | DarY'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الإصدار: 2.0.0'),
            const SizedBox(height: DarYSpacing.sm),
            const Text('منصة عقارية احترافية عالمية'),
            const SizedBox(height: DarYSpacing.sm),
            Text(
              'تطبيق داري يساعدك في البحث عن العقارات وإدارتها بسهولة',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: DarYAdvancedColors.textSecondary,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}
