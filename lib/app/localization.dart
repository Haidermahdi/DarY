import 'package:flutter/material.dart';

class AppLocalization {
  static const Locale arabic = Locale('ar');
  static const List<Locale> supportedLocales = [arabic];

  static String getAppName() => 'DarY';
  static String getLogin() => 'تسجيل الدخول';
  static String getRegister() => 'إنشاء حساب';
  static String getEmail() => 'البريد الإلكتروني';
  static String getPassword() => 'كلمة المرور';
  static String getPhone() => 'رقم الهاتف';
  static String getListings() => 'عقارات';
  static String getRequests() => 'طلبات';
  static String getChat() => 'محادثات';
  static String getProfile() => 'حسابي';
}

