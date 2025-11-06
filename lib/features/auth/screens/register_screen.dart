import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart' as provider;
import '../../../app/theme.dart';
import '../../../app/advanced_theme.dart';
import '../../../repositories/auth_repo.dart';

/// 🔐 Register Screen
/// Professional registration screen with Firebase integration

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepoProvider.notifier);

      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();

      // Register with Firebase using AuthRepo (which handles Firestore creation)
      debugPrint('🔐 Registering new user: $email');
      
      final credential = await authRepo.registerWithEmail(
        email,
        password,
        name: name.isNotEmpty ? name : null,
        phone: phone.isNotEmpty ? phone : null,
      );
      
      // If profile was already created but we have additional data, update it
      // (This handles edge cases where profile exists but missing some fields)
      if (credential.user != null) {
        final updateData = <String, dynamic>{};
        
        if (phone.isNotEmpty) {
          updateData['phone'] = phone;
        }
        
        if (name.isNotEmpty) {
          updateData['name'] = name;
        }
        
        // Only update if we have data to update
        if (updateData.isNotEmpty) {
          await authRepo.updateUserProfile(updateData);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('تم التسجيل بنجاح! 🎉'),
            backgroundColor: DarYAdvancedColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        // Navigate to home
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            context.go('/home');
          }
        });
      }
    } catch (e) {
      debugPrint('❌ Registration error: $e');
      debugPrint('❌ Error type: ${e.runtimeType}');
      debugPrint('❌ Error details: ${e.toString()}');
      
      if (mounted) {
        String errorMessage = 'حدثت مشكلة في التسجيل';
        
        final errorString = e.toString().toLowerCase();
        
        if (errorString.contains('email-already-in-use') || errorString.contains('email already exists')) {
          errorMessage = 'البريد الإلكتروني مستخدم بالفعل. حاول تسجيل الدخول بدلاً من ذلك';
        } else if (errorString.contains('weak-password') || errorString.contains('password should be at least')) {
          errorMessage = 'كلمة المرور ضعيفة. يجب أن تحتوي على 6 أحرف على الأقل';
        } else if (errorString.contains('invalid-email') || errorString.contains('invalid email')) {
          errorMessage = 'البريد الإلكتروني غير صحيح. يرجى التحقق من البريد المدخل';
        } else if (errorString.contains('network') || errorString.contains('connection')) {
          errorMessage = 'مشكلة في الاتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى';
        } else if (errorString.contains('operation-not-allowed')) {
          errorMessage = 'طريقة التسجيل غير مفعلة. يرجى الاتصال بالدعم الفني';
        } else if (errorString.contains('too-many-requests')) {
          errorMessage = 'عدد محاولات كثيرة. يرجى المحاولة لاحقاً';
        } else if (errorString.contains('configuration_not_found') || 
                   errorString.contains('configuration not found') ||
                   errorString.contains('CONFIGURATION_NOT_FOUND')) {
          errorMessage = '⚠️ خطأ في إعدادات Firebase\nيرجى تفعيل Email/Password في Firebase Console:\nAuthentication → Sign-in method → Email/Password → Enable';
        } else {
          // Show more details for debugging
          errorMessage = 'حدثت مشكلة في التسجيل: ${e.toString().split(':').last.trim()}';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: DarYAdvancedColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
          color: DarYColors.textDark,
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              DarYColors.primary.withOpacity(0.05),
              DarYColors.accent.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // Logo & Title
                _buildHeader(theme),

                const SizedBox(height: 40),

                // Register Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _nameController,
                        label: 'الاسم الكامل',
                        hint: 'أدخل اسمك الكامل',
                        icon: Icons.person_rounded,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'يرجى إدخال الاسم';
                          }
                          if (value.trim().length < 3) {
                            return 'الاسم يجب أن يكون 3 أحرف على الأقل';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _emailController,
                        label: 'البريد الإلكتروني',
                        hint: 'example@dary.app',
                        icon: Icons.email_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال البريد الإلكتروني';
                          }
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'البريد الإلكتروني غير صحيح';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _phoneController,
                        label: 'رقم الهاتف',
                        hint: '+964 770 000 0000',
                        icon: Icons.phone_android_rounded,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال رقم الهاتف';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _passwordController,
                        label: 'كلمة المرور',
                        hint: '••••••',
                        icon: Icons.lock_rounded,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: DarYColors.grey,
                          ),
                          onPressed: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال كلمة المرور';
                          }
                          if (value.length < 6) {
                            return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _confirmPasswordController,
                        label: 'تأكيد كلمة المرور',
                        hint: '••••••',
                        icon: Icons.lock_outline_rounded,
                        obscureText: _obscureConfirmPassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                            color: DarYColors.grey,
                          ),
                          onPressed: () {
                            setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                          },
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى تأكيد كلمة المرور';
                          }
                          if (value != _passwordController.text) {
                            return 'كلمة المرور غير متطابقة';
                          }
                          return null;
                        },
                        theme: theme,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Register Button
                _buildRegisterButton(theme),

                const SizedBox(height: 24),

                // Login Link
                _buildLoginLink(theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        // Logo
        Hero(
          tag: 'app_logo',
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  DarYColors.primary,
                  DarYColors.primaryLight,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: DarYColors.primary.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'دار',
                style: theme.textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        )
            .animate()
            .scale(
              duration: 600.ms,
              curve: Curves.elasticOut,
            )
            .shimmer(delay: 600.ms, duration: 1000.ms),

        const SizedBox(height: 24),

        Text(
          'إنشاء حساب جديد',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: DarYColors.textDark,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.3, end: 0),

        const SizedBox(height: 8),

        Text(
          'انضم إلى داري وابدأ رحلتك في البحث عن بيت أحلامك',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: DarYColors.textGrey,
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 300.ms),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    required ThemeData theme,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: DarYColors.primary),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: DarYColors.grey.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: DarYColors.grey.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: DarYColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: DarYColors.error, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildRegisterButton(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _register,
        style: ElevatedButton.styleFrom(
          backgroundColor: DarYColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          shadowColor: DarYColors.primary.withOpacity(0.4),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_add_rounded),
                  const SizedBox(width: 12),
                  Text(
                    'إنشاء الحساب',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    ).animate().fadeIn(delay: 600.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildLoginLink(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'لديك حساب بالفعل؟ ',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: DarYColors.textGrey,
          ),
        ),
        TextButton(
          onPressed: () => context.pop(),
          child: const Text(
            'سجل دخول',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 700.ms);
  }
}

