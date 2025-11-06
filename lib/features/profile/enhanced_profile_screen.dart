import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../app/advanced_theme.dart';
import '../../app/demo_user.dart';

/// 👤 Enhanced Profile Screen
/// Modern SliverAppBar with all functional options

class EnhancedProfileScreen extends StatefulWidget {
  const EnhancedProfileScreen({super.key});

  @override
  State<EnhancedProfileScreen> createState() => _EnhancedProfileScreenState();
}

class _EnhancedProfileScreenState extends State<EnhancedProfileScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = _auth.currentUser;
      
      // Use Demo User if no Firebase user
      if (user == null) {
        setState(() {
          _userData = {
            'displayName': DemoUser.getUserDisplayName(),
            'email': DemoUser.getUserEmail(),
            'phone': DemoUser.getUserPhone(),
            'photoURL': DemoUser.getUserPhotoURL(),
          };
          _isLoading = false;
        });
        return;
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();
      
      setState(() {
        _userData = doc.exists ? doc.data() : {
          'displayName': user.displayName ?? 'مستخدم',
          'email': user.email ?? '',
          'photoURL': user.photoURL,
        };
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading user data: $e');
      // Fallback to demo user on error
      setState(() {
        _userData = {
          'displayName': DemoUser.getUserDisplayName(),
          'email': DemoUser.getUserEmail(),
          'phone': DemoUser.getUserPhone(),
          'photoURL': DemoUser.getUserPhotoURL(),
        };
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Always show profile (use demo user if needed)
    // No need to check for authentication

    return Scaffold(
      backgroundColor: DarYAdvancedColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: _isLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(DarYSpacing.xl),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : _buildProfileContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final displayName = _userData?['displayName'] ?? _auth.currentUser?.displayName ?? 'مستخدم';
    final photoURL = _userData?['photoURL'] ?? _auth.currentUser?.photoURL;

    return SliverAppBar(
      expandedHeight: 200.0,
      floating: false,
      pinned: true,
      backgroundColor: DarYAdvancedColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          displayName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            shadows: [
              Shadow(
                color: Colors.black26,
                offset: Offset(0, 1),
                blurRadius: 3,
              ),
            ],
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                DarYAdvancedColors.primary,
                DarYAdvancedColors.primaryDark,
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40), // AppBar padding
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    backgroundImage: photoURL != null
                        ? CachedNetworkImageProvider(photoURL)
                        : null,
                    child: photoURL == null
                        ? const Icon(
                            Icons.person,
                            size: 50,
                            color: DarYAdvancedColors.primary,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 60), // Space for title
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent() {
    return Padding(
      padding: const EdgeInsets.all(DarYSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInfoCard(),
          const SizedBox(height: DarYSpacing.lg),
          _buildMenuSection(),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    final email = _userData?['email'] ?? _auth.currentUser?.email ?? '';
    final phone = _userData?['phone'] ?? 'غير محدد';

    return Container(
      padding: const EdgeInsets.all(DarYSpacing.lg),
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.email_outlined, 'البريد الإلكتروني', email),
          const Divider(height: DarYSpacing.lg),
          _buildInfoRow(Icons.phone_outlined, 'رقم الهاتف', phone),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(DarYSpacing.sm),
          decoration: BoxDecoration(
            color: DarYAdvancedColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(DarYRadius.md),
          ),
          child: Icon(icon, color: DarYAdvancedColors.primary, size: 20),
        ),
        const SizedBox(width: DarYSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: DarYAdvancedColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: DarYAdvancedColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection() {
    return Column(
      children: [
        _buildMenuCard(
          icon: Icons.edit_outlined,
          title: 'تعديل الملف الشخصي',
          subtitle: 'تحديث معلوماتك الشخصية',
          color: DarYAdvancedColors.primary,
          onTap: () => context.push('/profile/edit'),
        ),
        const SizedBox(height: DarYSpacing.md),
        _buildMenuCard(
          icon: Icons.favorite_outline,
          title: 'المفضلة',
          subtitle: 'العقارات المحفوظة',
          color: Colors.red,
          onTap: () => context.push('/favorites'),
        ),
        const SizedBox(height: DarYSpacing.md),
        _buildMenuCard(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'محادثاتي',
          subtitle: 'رسائلك ومحادثاتك',
          color: Colors.green,
          onTap: () => context.push('/my-conversations'),
        ),
        const SizedBox(height: DarYSpacing.md),
        _buildMenuCard(
          icon: Icons.home_work_outlined,
          title: 'عقاراتي',
          subtitle: 'إدارة إعلاناتك',
          color: Colors.orange,
          onTap: () => context.push('/profile/my-listings'),
        ),
        const SizedBox(height: DarYSpacing.md),
        _buildMenuCard(
          icon: Icons.settings_outlined,
          title: 'الإعدادات',
          subtitle: 'المظهر، اللغة، الإشعارات',
          color: Colors.blueGrey,
          onTap: () => context.push('/profile/settings'),
        ),
        const SizedBox(height: DarYSpacing.md),
        _buildMenuCard(
          icon: Icons.logout,
          title: 'تسجيل الخروج',
          subtitle: 'الخروج من الحساب',
          color: Colors.red.shade700,
          onTap: _handleLogout,
        ),
      ],
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: DarYAdvancedColors.surface,
        borderRadius: BorderRadius.circular(DarYRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DarYSpacing.lg,
          vertical: DarYSpacing.sm,
        ),
        leading: Container(
          padding: const EdgeInsets.all(DarYSpacing.sm),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(DarYRadius.md),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: DarYAdvancedColors.textDark,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: DarYAdvancedColors.textSecondary,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_left,
          color: DarYAdvancedColors.textTertiary,
        ),
        onTap: onTap,
      ),
    );
  }

  Future<void> _handleLogout() async {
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

    if (confirm == true && mounted) {
      try {
        await _auth.signOut();
        if (mounted) {
          context.go('/auth/login');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('حدث خطأ: $e')),
          );
        }
      }
    }
  }
}
