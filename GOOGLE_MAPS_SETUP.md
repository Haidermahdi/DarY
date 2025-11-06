# 🗺️ إعداد Google Maps API Key

## المشكلة الحالية
التطبيق مثبت بنجاح، لكن ميزة الخريطة معطلة مؤقتاً لأن Google Maps تحتاج إلى API Key حقيقي.

## الحل

### الخطوة 1: الحصول على Google Maps API Key

1. اذهب إلى [Google Cloud Console](https://console.cloud.google.com/)
2. قم بإنشاء مشروع جديد أو اختر مشروع موجود
3. فعّل **Maps SDK for Android** من قائمة APIs
4. اذهب إلى **Credentials** (بيانات الاعتماد)
5. انقر على **CREATE CREDENTIALS** > **API Key**
6. احتفظ بالـ API Key الذي يظهر لك

### الخطوة 2: إضافة API Key إلى التطبيق

افتح ملف `android/app/src/main/AndroidManifest.xml` واستبدل السطر:

```xml
android:value="YOUR_GOOGLE_MAPS_API_KEY_HERE" />
```

بـ:

```xml
android:value="AIzaSy..." /> <!-- ضع API Key الخاص بك هنا -->
```

### الخطوة 3: إعادة تفعيل ميزة الخريطة

في ملف `lib/screens/world_class_home_screen.dart`، استبدل:

```dart
onTap: () {
  // TODO: Add Google Maps API Key to enable map feature
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('ميزة الخريطة قريباً - يجب إضافة Google Maps API Key'),
      duration: Duration(seconds: 2),
    ),
  );
},
```

بـ:

```dart
onTap: () => context.push('/map'),
```

وغيّر النص من:
```dart
'عرض على الخريطة (قريباً)'
```

إلى:
```dart
'عرض على الخريطة'
```

### الخطوة 4: إعادة بناء التطبيق

```bash
flutter clean
flutter pub get
flutter run -d <device_id>
```

## ✅ التطبيق الحالي يعمل بكامل مميزاته ما عدا الخريطة

**الميزات المتاحة الآن:**
- ✨ شاشة Splash احترافية مع animation
- 🏠 شاشة Home بتصميم عالمي
- 📱 قوائم العقارات مع صور متعددة
- 🔍 البحث والفلترة المتقدمة
- ❤️ المفضلة
- 👤 الملف الشخصي
- 🔐 تسجيل دخول احترافي
- 📢 إعلانات ترويجية (Promo Slider)
- 🌓 Dark Mode
- 🇸🇦 دعم RTL كامل
- ⚡ أداء عالي مع cached images

**الميزات قيد الانتظار:**
- 🗺️ الخريطة التفاعلية (تحتاج Google Maps API Key)

## 💰 التكلفة

Google Maps مجاني حتى:
- 28,000 عرض خريطة شهرياً
- 40,000 طلب Static Map شهرياً

هذا كافٍ للتطوير والاختبار! 🎉

