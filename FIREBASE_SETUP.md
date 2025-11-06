# 🔥 إعداد Firebase للتطبيق

## ⚠️ خطأ CONFIGURATION_NOT_FOUND

إذا واجهت هذا الخطأ عند محاولة التسجيل:
```
[firebase_auth/unknown] An internal error has occurred. [ CONFIGURATION_NOT_FOUND ]
```

فهذا يعني أن **Email/Password Authentication** غير مفعّل في Firebase Console.

## ✅ الحل السريع

### 1. افتح Firebase Console
اذهب إلى: https://console.firebase.google.com/

### 2. اختر مشروعك
- اختر مشروع `dary-9506e` (أو اسم المشروع الخاص بك)

### 3. فعّل Email/Password Authentication
1. اذهب إلى **Authentication** من القائمة الجانبية
2. اضغط على **Sign-in method** (أو "طرق تسجيل الدخول")
3. ابحث عن **Email/Password** في القائمة
4. اضغط على **Email/Password**
5. فعّل المفتاح بجانب **Enable**
6. اضغط **Save**

### 4. إضافة SHA Certificate (لـ Android)
إذا كنت تطور على Android، قد تحتاج لإضافة SHA certificate:

1. افتح Terminal/Command Prompt
2. شغّل الأمر التالي:
   ```bash
   cd android
   ./gradlew signingReport
   ```
   أو على Windows:
   ```powershell
   cd android
   .\gradlew signingReport
   ```

3. انسخ SHA-1 و SHA-256 من المخرجات
4. في Firebase Console:
   - اذهب إلى **Project Settings** (⚙️)
   - اختر تطبيق Android
   - أضف SHA-1 و SHA-256 في قسم "SHA certificate fingerprints"

### 5. أعد تشغيل التطبيق
بعد تفعيل Email/Password، أعد تشغيل التطبيق وحاول التسجيل مرة أخرى.

---

## 📝 ملاحظات إضافية

- **reCAPTCHA**: Firebase قد يطلب منك إعداد reCAPTCHA تلقائياً. اتبع التعليمات إذا ظهرت.

- **App Check**: التحذير حول "No AppCheckProvider installed" يمكن تجاهله حالياً (إنه ليس خطأ حرج).

- **التأكد من الإعدادات**:
  - تأكد أن `google-services.json` موجود في `android/app/`
  - تأكد أن `firebase_options.dart` محدّث مع بيانات مشروعك

---

## 🔗 روابط مفيدة

- [Firebase Authentication Documentation](https://firebase.google.com/docs/auth)
- [FlutterFire Setup Guide](https://firebase.flutter.dev/docs/overview)
