/// 🔐 بيانات افتراضية للاختبار
/// Demo Credentials for Testing
library;

class DemoCredentials {
  // بيانات المستخدمين الافتراضيين
  static const demoUsers = [
    {
      'email': 'user@dary.app',
      'password': '123456',
      'name': 'مستخدم تجريبي',
      'phone': '+9647700000000',
      'role': 'user',
    },
    {
      'email': 'admin@dary.app',
      'password': 'admin123',
      'name': 'المدير',
      'phone': '+9647700000001',
      'role': 'admin',
    },
    {
      'email': 'owner@dary.app',
      'password': 'owner123',
      'name': 'مالك عقار',
      'phone': '+9647700000002',
      'role': 'owner',
    },
  ];

  // البريد الافتراضي
  static const String defaultEmail = 'user@dary.app';
  
  // كلمة المرور الافتراضية
  static const String defaultPassword = '123456';
  
  // رقم الهاتف الافتراضي
  static const String defaultPhone = '+9647700000000';
  
  // OTP الافتراضي
  static const String defaultOTP = '123456';

  /// التحقق من بيانات الدخول
  static bool validateCredentials(String email, String password) {
    for (var user in demoUsers) {
      if (user['email'] == email && user['password'] == password) {
        return true;
      }
    }
    return false;
  }

  /// الحصول على معلومات المستخدم
  static Map<String, dynamic>? getUserByEmail(String email) {
    for (var user in demoUsers) {
      if (user['email'] == email) {
        return user;
      }
    }
    return null;
  }

  /// التحقق من OTP
  static bool validateOTP(String otp) {
    return otp == defaultOTP;
  }
}

/// 📝 كيفية الاستخدام:
/// 
/// **للدخول السريع:**
/// - البريد: user@dary.app
/// - كلمة المرور: 123456
/// 
/// **أو اضغط زر "تخطي" للدخول مباشرة!**
/// 
/// **حسابات أخرى:**
/// 1. المدير:
///    - البريد: admin@dary.app
///    - كلمة المرور: admin123
/// 
/// 2. مالك عقار:
///    - البريد: owner@dary.app
///    - كلمة المرور: owner123
/// 
/// **تسجيل الدخول بالهاتف:**
/// - رقم الهاتف: +9647700000000
/// - كود التحقق: 123456

