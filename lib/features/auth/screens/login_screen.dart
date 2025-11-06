import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../common/app_button.dart';
import '../../common/app_text_field.dart';
import '../../../repositories/auth_repo.dart';
import '../../../app/demo_credentials.dart';
import '../../../app/theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // 🔐 التحقق من البيانات الافتراضية أولاً
      if (DemoCredentials.validateCredentials(email, password)) {
        // تسجيل دخول ناجح مع البيانات الافتراضية
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('مرحباً بك! 👋'),
              backgroundColor: DarYColors.success,
            ),
          );
          context.go('/home');
        }
      } else {
        // محاولة تسجيل الدخول عبر Firebase
        final authRepo = ref.read(authRepoProvider.notifier);
        await authRepo.loginWithEmail(email, password);
        if (mounted) {
          context.go('/home');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تسجيل الدخول\nجرب البيانات الافتراضية:\nuser@dary.app / 123456'),
            backgroundColor: DarYColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // 🚀 تخطي تسجيل الدخول والذهاب مباشرة للتطبيق
  void _skipLogin() {
    context.go('/home');
  }

  // 📝 ملء البيانات الافتراضية
  void _fillDemoCredentials() {
    setState(() {
      _emailController.text = DemoCredentials.defaultEmail;
      _passwordController.text = DemoCredentials.defaultPassword;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم ملء البيانات الافتراضية ✓'),
        backgroundColor: DarYColors.info,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل الدخول'),
        actions: [
          // 🚀 زر التخطي
          TextButton.icon(
            onPressed: _skipLogin,
            icon: const Icon(Icons.skip_next_rounded),
            label: const Text('تخطي'),
            style: TextButton.styleFrom(
              foregroundColor: DarYColors.primary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                // Logo
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: DarYColors.primary,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: DarYColors.primary.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'داري',
                      style: GoogleFonts.tajawal(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 28,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                const SizedBox(height: 24),
                Text(
                  'مرحباً بك',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn().slideY(begin: -0.2, end: 0),
                const SizedBox(height: 8),
                Text(
                  'سجل دخولك للبدء',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: DarYColors.textGrey,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 32),
                
                // 📝 بطاقة البيانات الافتراضية
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: DarYColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: DarYColors.info.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: DarYColors.info,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'بيانات تجريبية للاختبار',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: DarYColors.info,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'البريد: ${DemoCredentials.defaultEmail}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'كلمة المرور: ${DemoCredentials.defaultPassword}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _fillDemoCredentials,
                        icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
                        label: const Text('ملء تلقائي'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DarYColors.info,
                          side: BorderSide(color: DarYColors.info),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 24),
                AppTextField(
                  label: 'البريد الإلكتروني',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال البريد الإلكتروني';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.2, end: 0),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'كلمة المرور',
                  controller: _passwordController,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال كلمة المرور';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2, end: 0),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _login,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.login_rounded),
                  label: Text(_isLoading ? 'جاري تسجيل الدخول...' : 'تسجيل الدخول'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: DarYColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.95, 0.95)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ليس لديك حساب؟ ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        // TODO: Navigate to register screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('شاشة التسجيل - قريباً')),
                        );
                      },
                      child: const Text('سجل الآن'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push('/auth/phone-otp?phone='),
                  icon: const Icon(Icons.phone),
                  label: const Text('تسجيل الدخول بالهاتف'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

