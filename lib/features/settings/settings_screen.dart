import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/localization/locale_controller.dart';
import '../../app/advanced_theme.dart';
import '../../app/seeder.dart';
import '../../services/firestore_service.dart';

/// ⚙️ Settings Screen
/// Comprehensive settings with Theme, Language, Notifications, etc.

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeController = context.watch<ThemeController>();

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      appBar: AppBar(
        title: const Text('الإعدادات'),
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: DarYSpacing.lg),
        children: [
          // Theme Section
          _buildSectionHeader('المظهر', Icons.palette_outlined),
          _buildThemeModeSelector(context, themeController),
          
          const Divider(height: DarYSpacing.xl),
          
          // Language Section
          _buildSectionHeader('اللغة', Icons.language),
          _buildLanguageSelector(context),
          
          const Divider(height: DarYSpacing.xl),
          
          // Notifications Section
          _buildSectionHeader('الإشعارات', Icons.notifications_outlined),
          _buildNotificationToggles(context),
          
          const Divider(height: DarYSpacing.xl),
          
          // Account Section
          _buildSectionHeader('الحساب', Icons.account_circle_outlined),
          _buildAccountOptions(context),
          
          const Divider(height: DarYSpacing.xl),
          
          // Data Management Section
          _buildSectionHeader('إدارة البيانات', Icons.storage),
          _buildDataManagementOptions(context),
          
          const SizedBox(height: DarYSpacing.xl),
          
          // App Info
          _buildAppInfo(context),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DarYSpacing.lg,
        DarYSpacing.md,
        DarYSpacing.lg,
        DarYSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: DarYAdvancedColors.primary, size: 20),
          const SizedBox(width: DarYSpacing.sm),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: DarYAdvancedColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeModeSelector(BuildContext context, ThemeController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildThemeOption(
            context,
            controller,
            ThemeMode.system,
            'النظام',
            'اتبع إعدادات الجهاز',
            Icons.brightness_auto,
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          _buildThemeOption(
            context,
            controller,
            ThemeMode.light,
            'فاتح',
            'مظهر نهاري مريح للعين',
            Icons.light_mode,
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          _buildThemeOption(
            context,
            controller,
            ThemeMode.dark,
            'داكن',
            'مظهر ليلي يوفر البطارية',
            Icons.dark_mode,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    ThemeController controller,
    ThemeMode mode,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final isSelected = controller.themeMode == mode;
    
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.lg,
        vertical: DarYSpacing.xs,
      ),
      leading: Container(
        padding: const EdgeInsets.all(DarYSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected 
              ? DarYAdvancedColors.primary.withOpacity(0.1)
              : DarYAdvancedColors.greyLight,
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        child: Icon(
          icon,
          color: isSelected ? DarYAdvancedColors.primary : DarYAdvancedColors.textSecondary,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? DarYAdvancedColors.primary : DarYAdvancedColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: DarYAdvancedColors.textSecondary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: DarYAdvancedColors.primary)
          : null,
      onTap: () => controller.setThemeMode(mode),
    );
  }

  Widget _buildLanguageSelector(BuildContext context) {
    final localeController = context.watch<LocaleController>();
    final currentLocale = localeController.locale.languageCode;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildLanguageOption(
            context,
            localeController,
            'العربية',
            'AR',
            'ar',
            currentLocale == 'ar',
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          _buildLanguageOption(
            context,
            localeController,
            'English',
            'EN',
            'en',
            currentLocale == 'en',
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    LocaleController controller,
    String title,
    String code,
    String languageCode,
    bool isSelected,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.lg,
        vertical: DarYSpacing.xs,
      ),
      leading: Container(
        padding: const EdgeInsets.all(DarYSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected 
              ? DarYAdvancedColors.primary.withOpacity(0.1)
              : DarYAdvancedColors.greyLight,
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        child: Text(
          code,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSelected ? DarYAdvancedColors.primary : DarYAdvancedColors.textSecondary,
          ),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? DarYAdvancedColors.primary : DarYAdvancedColors.textDark,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: DarYAdvancedColors.primary)
          : null,
      onTap: () async {
        await controller.setLocale(Locale(languageCode));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                languageCode == 'ar' 
                    ? 'تم التبديل إلى العربية' 
                    : 'Switched to English',
              ),
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
    );
  }

  Widget _buildNotificationToggles(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSwitchTile(
            context,
            'إشعارات جديدة',
            'تلقي إشعارات عن العقارات الجديدة',
            Icons.notifications_active,
            true,
            (value) {
              // TODO: Save notification preference
            },
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          _buildSwitchTile(
            context,
            'رسائل الدردشة',
            'تلقي إشعارات عن الرسائل الجديدة',
            Icons.chat_bubble_outline,
            true,
            (value) {
              // TODO: Save chat notification preference
            },
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          _buildSwitchTile(
            context,
            'تحديثات العقارات',
            'تلقي إشعارات عن تحديثات العقارات المفضلة',
            Icons.favorite_border,
            false,
            (value) {
              // TODO: Save favorites notification preference
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.lg,
        vertical: DarYSpacing.xs,
      ),
      secondary: Container(
        padding: const EdgeInsets.all(DarYSpacing.sm),
        decoration: BoxDecoration(
          color: DarYAdvancedColors.greyLight,
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        child: Icon(icon, color: DarYAdvancedColors.textSecondary),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: DarYAdvancedColors.textDark,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: DarYAdvancedColors.textSecondary,
        ),
      ),
      value: value,
      activeColor: DarYAdvancedColors.primary,
      onChanged: onChanged,
    );
  }

  Widget _buildAccountOptions(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DarYSpacing.lg,
              vertical: DarYSpacing.xs,
            ),
            leading: Container(
              padding: const EdgeInsets.all(DarYSpacing.sm),
              decoration: BoxDecoration(
                color: DarYAdvancedColors.greyLight,
                borderRadius: BorderRadius.circular(DarYRadius.md),
              ),
              child: const Icon(Icons.email_outlined, color: DarYAdvancedColors.textSecondary),
            ),
            title: const Text('البريد الإلكتروني'),
            subtitle: Text(user?.email ?? 'غير متصل'),
            trailing: const Icon(Icons.chevron_left, color: DarYAdvancedColors.textSecondary),
            onTap: () {
              // TODO: Email change screen
            },
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DarYSpacing.lg,
              vertical: DarYSpacing.xs,
            ),
            leading: Container(
              padding: const EdgeInsets.all(DarYSpacing.sm),
              decoration: BoxDecoration(
                color: DarYAdvancedColors.greyLight,
                borderRadius: BorderRadius.circular(DarYRadius.md),
              ),
              child: const Icon(Icons.lock_outline, color: DarYAdvancedColors.textSecondary),
            ),
            title: const Text('تغيير كلمة المرور'),
            trailing: const Icon(Icons.chevron_left, color: DarYAdvancedColors.textSecondary),
            onTap: () {
              // TODO: Password change screen
            },
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DarYSpacing.lg,
              vertical: DarYSpacing.xs,
            ),
            leading: Container(
              padding: const EdgeInsets.all(DarYSpacing.sm),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(DarYRadius.md),
              ),
              child: const Icon(Icons.logout, color: Colors.red),
            ),
            title: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
            ),
            trailing: const Icon(Icons.chevron_left, color: Colors.red),
            onTap: () => _handleLogout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDataManagementOptions(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DarYSpacing.md),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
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
              child: const Icon(Icons.cloud_upload, color: DarYAdvancedColors.primary),
            ),
            title: const Text(
              'استيراد البيانات التجريبية',
              style: TextStyle(
                color: DarYAdvancedColors.textDark,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: const Text(
              'استيراد العقارات التجريبية من ملف JSON إلى Firestore',
              style: TextStyle(
                fontSize: 12,
                color: DarYAdvancedColors.textSecondary,
              ),
            ),
            trailing: const Icon(Icons.chevron_left, color: DarYAdvancedColors.textSecondary),
            onTap: () => _handleImportData(context),
          ),
          const Divider(height: 1, indent: DarYSpacing.lg, endIndent: DarYSpacing.lg),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DarYSpacing.lg,
              vertical: DarYSpacing.xs,
            ),
            leading: Container(
              padding: const EdgeInsets.all(DarYSpacing.sm),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(DarYRadius.md),
              ),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            title: const Text(
              'حذف جميع العقارات',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: const Text(
              'حذف جميع العقارات من قاعدة البيانات',
              style: TextStyle(
                fontSize: 12,
                color: DarYAdvancedColors.textSecondary,
              ),
            ),
            trailing: const Icon(Icons.chevron_left, color: Colors.red),
            onTap: () => _handleClearData(context),
          ),
        ],
      ),
    );
  }

  Future<void> _handleImportData(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('استيراد البيانات'),
        content: const Text('هل تريد استيراد العقارات التجريبية إلى Firestore؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: DarYAdvancedColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('استيراد'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        final seeder = Seeder(FirestoreService());
        await seeder.seedListings();

        if (context.mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ تم استيراد البيانات بنجاح!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ حدث خطأ: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  Future<void> _handleClearData(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف البيانات'),
        content: const Text(
          'هل أنت متأكد من حذف جميع العقارات؟\nهذه العملية لا يمكن التراجع عنها!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        final seeder = Seeder(FirestoreService());
        await seeder.clearListings();

        if (context.mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ تم حذف جميع العقارات'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ حدث خطأ: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  Widget _buildAppInfo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DarYSpacing.lg),
      child: Column(
        children: [
          Text(
            'DarY - دار Y',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: DarYAdvancedColors.primary,
            ),
          ),
          const SizedBox(height: DarYSpacing.xs),
          const Text(
            'الإصدار 1.0.0',
            style: TextStyle(
              fontSize: 14,
              color: DarYAdvancedColors.textSecondary,
            ),
          ),
          const SizedBox(height: DarYSpacing.sm),
          Text(
            'منصة عقارية احترافية',
            style: TextStyle(
              fontSize: 12,
              color: DarYAdvancedColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await FirebaseAuth.instance.signOut();
        if (context.mounted) {
          context.go('/auth/login');
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('حدث خطأ: $e')),
          );
        }
      }
    }
  }
}

