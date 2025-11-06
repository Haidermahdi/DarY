# دليل الاستخدام - التحسينات الجديدة

## 🚀 البدء السريع

### 1. استيراد البيانات الوهمية (Seed Data)

```dart
import 'package:dar_y/app/seeder.dart';
import 'package:dar_y/services/firestore_service.dart';

// في أي مكان في التطبيق (مثلاً في صفحة Admin أو Debug)
final seeder = Seeder(FirestoreService());
await seeder.seedListings(); // يستورد 5 إعلانات وهمية
```

### 2. استخدام الشاشة المحسنة

قم بتحديث `lib/app/router.dart`:

```dart
GoRoute(
  path: '/listings',
  builder: (context, state) => const EnhancedListingsScreen(), // بدلاً من ListingsScreen
),
```

### 3. إضافة Google Maps API Key

#### Android:
في `android/app/src/main/AndroidManifest.xml`:

```xml
<application>
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_API_KEY_HERE"/>
</application>
```

#### iOS:
في `ios/Runner/AppDelegate.swift`:

```swift
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

## 📋 الميزات المتاحة

### ✅ شاشة القائمة المحسنة
- شريط بحث تفاعلي
- زر تحديد الموقع
- زر الفلتر
- Toggle بين القائمة والخريطة

### ✅ بطاقات محسنة
- Carousel للصور
- ملصقات (Featured, Verified, Google)
- عرض العنوان بالعربي والإنجليزي
- تنسيق السعر (K/M)
- جميع المواصفات

### ✅ نظام فلترة متقدم
- فلترة حسب النوع (إيجار/بيع)
- فلترة حسب نوع العقار
- نطاق السعر
- نطاق المساحة
- عدد الغرف والحمامات
- المميزات (مفروش، مميز، موثق)
- أنواع الفرز

## 🧪 الاختبار

### 1. استيراد Seed Data
```dart
// في console أو debug page
final seeder = Seeder(FirestoreService());
await seeder.seedListings();
```

### 2. اختبار الفلترة
- افتح الشاشة المحسنة
- اضغط على زر الفلتر
- جرب الفلاتر المختلفة
- اضغط "تطبيق الفلاتر"

### 3. اختبار البحث
- اكتب في شريط البحث
- جرب البحث عن: "كرادة"، "منصور"، إلخ

### 4. اختبار عرض الخريطة
- اضغط على Toggle "خريطة"
- (قريباً: ستظهر الخريطة)

## 📁 الملفات الجديدة

```
lib/
├── app/
│   └── seeder.dart                    # استيراد البيانات الوهمية
├── features/
│   └── listings/
│       ├── screens/
│       │   └── enhanced_listings_screen.dart  # الشاشة المحسنة
│       └── widgets/
│           ├── enhanced_listing_card.dart      # البطاقة المحسنة
│           └── enhanced_filters_sheet.dart     # واجهة الفلترة
assets/
└── seed_data.json                     # البيانات الوهمية (5 إعلانات)
```

## 🔧 الإعدادات المطلوبة

1. **Google Maps API Key**: 
   - احصل على API Key من [Google Cloud Console](https://console.cloud.google.com/)
   - فعّل APIs: Maps SDK for Android, Maps SDK for iOS, Places API

2. **Firebase**: 
   - تأكد من أن Firestore مفعّل
   - Collection name: `listings`

## 📝 ملاحظات

- Seed Data يحتوي حالياً على 5 إعلانات (يمكن إضافة المزيد)
- عرض الخريطة قيد التطوير
- Google Places Autocomplete يحتاج API Key

## 🐛 استكشاف الأخطاء

### مشكلة: Seed Data لا يستورد
- تأكد من أن `assets/seed_data.json` موجود
- تأكد من إضافة `assets/` في `pubspec.yaml`

### مشكلة: الشاشة لا تظهر
- تأكد من استخدام `EnhancedListingsScreen` في Router
- تأكد من تشغيل `flutter pub get`

### مشكلة: الفلاتر لا تعمل
- تأكد من تحديث `fetch()` method في `listings_repo.dart` لدعم الفلاتر الجديدة

