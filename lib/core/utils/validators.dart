/// ✅ Input Validators
/// Common validation utilities
library;

class Validators {
  // Email validation
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'البريد الإلكتروني غير صحيح';
    }
    
    return null;
  }
  
  // Password validation
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    
    return null;
  }
  
  // Phone validation (Iraq format)
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    
    // Remove spaces and dashes
    final cleanValue = value.replaceAll(RegExp(r'[\s-]'), '');
    
    // Iraq phone format: +964 or 07xx
    final phoneRegex = RegExp(r'^(\+964|0)?7[3-9][0-9]{8}$');
    
    if (!phoneRegex.hasMatch(cleanValue)) {
      return 'رقم الهاتف غير صحيح';
    }
    
    return null;
  }
  
  // Required field
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'هذا الحقل'} مطلوب';
    }
    return null;
  }
  
  // Minimum length
  static String? minLength(String? value, int min, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'هذا الحقل'} مطلوب';
    }
    
    if (value.length < min) {
      return '${fieldName ?? 'هذا الحقل'} يجب أن يكون $min أحرف على الأقل';
    }
    
    return null;
  }
  
  // Maximum length
  static String? maxLength(String? value, int max, [String? fieldName]) {
    if (value == null) return null;
    
    if (value.length > max) {
      return '${fieldName ?? 'هذا الحقل'} يجب ألا يتجاوز $max حرف';
    }
    
    return null;
  }
  
  // Numeric validation
  static String? numeric(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'هذا الحقل'} مطلوب';
    }
    
    if (double.tryParse(value) == null) {
      return '${fieldName ?? 'هذا الحقل'} يجب أن يكون رقماً';
    }
    
    return null;
  }
  
  // Price validation
  static String? price(String? value) {
    final numericError = numeric(value, 'السعر');
    if (numericError != null) return numericError;
    
    final price = double.parse(value!);
    if (price <= 0) {
      return 'السعر يجب أن يكون أكبر من صفر';
    }
    
    return null;
  }
  
  // Area validation
  static String? area(String? value) {
    final numericError = numeric(value, 'المساحة');
    if (numericError != null) return numericError;
    
    final area = double.parse(value!);
    if (area <= 0) {
      return 'المساحة يجب أن تكون أكبر من صفر';
    }
    
    return null;
  }
}

