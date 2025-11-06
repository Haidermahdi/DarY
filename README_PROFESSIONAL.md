# 🏡 **تطبيق دار Y** - تصميم احترافي عالمي

<div align="center">

![Status](https://img.shields.io/badge/Status-Professional-success)
![Design](https://img.shields.io/badge/Design-Material%203-blue)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)

### **تطبيق عقارات بتصميم احترافي يضاهي Airbnb • Bayut • Zillow**

</div>

---

## ✨ المميزات الاحترافية

### 🎨 **تصميم عصري وجذاب**
- ✅ Material 3 Design
- ✅ Dark Mode + Light Mode
- ✅ خط Cairo من Google Fonts
- ✅ ألوان فاخرة ومتناسقة
- ✅ RTL كامل للعربية

### 🚀 **Animations سلسة**
- ✅ Hero Animations
- ✅ Page Transitions
- ✅ Micro Animations
- ✅ Staggered Animations
- ✅ Elastic Effects

### 🏠 **واجهات احترافية**
- ✅ Splash Screen أنيق
- ✅ شريط بحث مع فلاتر متقدمة
- ✅ بطاقات عقارات مع Carousel
- ✅ صفحة تفاصيل شاملة (Tabs)
- ✅ Animated Bottom Navigation
- ✅ Toggle Map/List View

### 📍 **تكامل الخرائط**
- ✅ Google Maps
- ✅ Markers تفاعلية
- ✅ زر الاتجاهات
- ✅ نسخ الإحداثيات

### 🎯 **فلاتر ذكية**
- ✅ بحث نصي
- ✅ نوع الإعلان (بيع/إيجار)
- ✅ نوع العقار (شقة، بيت، أرض...)
- ✅ نطاق السعر
- ✅ الغرف والحمامات
- ✅ المساحة
- ✅ مفروش/موثق/مميز
- ✅ ترتيب متعدد

### 📊 **20 عقار تجريبي**
- ✅ من مناطق البصرة المختلفة
- ✅ صور احترافية من Unsplash
- ✅ بيانات واقعية

---

## 📱 لقطات الشاشة

> التطبيق قيد التشغيل الآن...
> 
> بعد فتح التطبيق ستشاهد:
> 
> 1. **Splash Screen** - بتأثيرات Fade + Scale
> 2. **الشاشة الرئيسية** - شريط بحث + فلاتر + Toggle
> 3. **البطاقات** - Carousel + Badges + تفاصيل
> 4. **صفحة التفاصيل** - معرض صور + Tabs + خريطة
> 5. **Bottom Navigation** - أنيميشن Scale + Shake

---

## 🎨 نظام الألوان

| العنصر | اللون | Hex Code |
|--------|------|----------|
| Primary (الأساسي) | 🟢 أخضر فاخر | `#1E8449` |
| Accent (الثانوي) | 🟡 ذهبي ناعم | `#F4D03F` |
| Background (Light) | ⬜ أبيض ناعم | `#F9F9F9` |
| Background (Dark) | ⬛ أسود غني | `#121212` |
| Text Dark | ⚫ رمادي داكن | `#2C3E50` |
| Success | ✅ أخضر | `#27AE60` |
| Error | ❌ أحمر | `#E74C3C` |
| Warning | ⚠️ برتقالي | `#F39C12` |
| Info | ℹ️ أزرق | `#3498DB` |

---

## 🛠️ التقنيات

### **Frontend:**
```
Flutter 3.x
Material 3
Riverpod (State Management)
GoRouter (Navigation)
```

### **Packages الرئيسية:**
```yaml
google_fonts: ^6.2.1              # خطوط احترافية
flutter_animate: ^4.5.0           # أنيميشنز
carousel_slider: ^5.0.0           # معرض صور
google_maps_flutter: ^2.9.0       # خرائط
flutter_staggered_animations      # حركات متدرجة
cached_network_image: ^3.3.1      # صور محسّنة
```

### **Backend:**
```
Firebase:
- Firestore (قاعدة البيانات)
- Storage (الصور)
- Auth (المصادقة)
- Messaging (الإشعارات)
```

---

## 📂 هيكل المشروع

```
dar_y/
├── lib/
│   ├── app/
│   │   ├── theme.dart                    # الثيمات الاحترافية
│   │   ├── router.dart                   # التنقل + Transitions
│   │   └── localization.dart             # RTL + i18n
│   │
│   ├── features/
│   │   ├── home/
│   │   │   ├── home_screen.dart         # الشاشة الرئيسية
│   │   │   └── animated_bottom_nav.dart # نافيجيشن متحرك
│   │   │
│   │   ├── listings/
│   │   │   ├── screens/
│   │   │   │   ├── professional_listings_screen.dart        # القائمة
│   │   │   │   └── professional_listing_details_screen.dart # التفاصيل
│   │   │   └── widgets/
│   │   │       ├── professional_listing_card.dart           # البطاقة
│   │   │       └── professional_filters_sheet.dart          # الفلاتر
│   │   │
│   │   ├── auth/                        # المصادقة
│   │   ├── chat/                        # المحادثات
│   │   ├── profile/                     # الملف الشخصي
│   │   └── requests/                    # الطلبات
│   │
│   ├── models/
│   │   └── listing.dart                 # نموذج العقار
│   │
│   ├── repositories/
│   │   └── listings_repo.dart           # الوصول للبيانات
│   │
│   └── main.dart                        # نقطة البداية
│
├── assets/
│   └── seed_data.json                   # 20 عقار تجريبي
│
├── android/                             # تكوين Android
├── ios/                                 # تكوين iOS
│
├── pubspec.yaml                         # التبعيات
├── PROFESSIONAL_DESIGN_GUIDE.md         # دليل التصميم الكامل
└── README_PROFESSIONAL.md               # هذا الملف
```

---

## 🚀 كيفية التشغيل

### **1. المتطلبات:**
```bash
Flutter SDK >= 3.0.0
Dart >= 3.0.0
Android Studio / Xcode
```

### **2. Clone + Install:**
```bash
cd C:\dar_y
flutter pub get
```

### **3. Firebase Setup:**
```bash
# تأكد من وجود ملفات Firebase:
# - android/app/google-services.json
# - ios/Runner/GoogleService-Info.plist
```

### **4. تشغيل التطبيق:**
```bash
# على Android
flutter run -d <device_id>

# على iOS
flutter run -d <device_id>

# للحصول على قائمة الأجهزة
flutter devices
```

### **5. استيراد البيانات التجريبية:**
داخل التطبيق، في أي مكان (مثلاً Settings):
```dart
import 'package:dar_y/app/seeder.dart';

final seeder = Seeder();
await seeder.seedListings();
```

أو يمكنك استدعاءها مرة واحدة في `main.dart`:
```dart
// في main() قبل runApp
final seeder = Seeder();
await seeder.seedListings();
```

---

## 📋 نقاط الاختبار

### ✅ **تم:**
- [x] Splash Screen مع Animations
- [x] الشاشة الرئيسية (بحث + فلاتر + toggle)
- [x] البطاقات مع Carousel وBadges
- [x] صفحة التفاصيل (Gallery + Tabs + Map)
- [x] Filters Sheet احترافي
- [x] Map View مع Markers
- [x] Animated Bottom Navigation
- [x] Hero Animations
- [x] Page Transitions
- [x] Dark Mode
- [x] RTL Support
- [x] 20 عقار تجريبي

### 🔄 **قيد العمل:**
- [ ] Google Maps API Key (أضفه في android/app/src/main/AndroidManifest.xml)
- [ ] أرقام هواتف حقيقية للتواصل
- [ ] تفعيل Firebase Authentication

### 🎯 **مستقبلاً:**
- [ ] صفحة المفضلة
- [ ] البحث بالصوت
- [ ] المقارنة بين العقارات
- [ ] الإشعارات الذكية
- [ ] شات مباشر
- [ ] جولة افتراضية 360°

---

## 🎨 التصميم بالتفصيل

### **1. Splash Screen:**
- Gradient أخضر جميل
- شعار بـ Shadow ناعم
- Fade + Scale Animation
- مؤشر تحميل أنيق
- **المدة:** 3 ثوان

### **2. الشاشة الرئيسية:**
- شريط بحث دائري مع أيقونة
- زر موقع منفصل بـ Shadow
- شريط فلاتر سريع
- Toggle List/Map مع أنيميشن
- FAB لإضافة إعلان جديد

### **3. البطاقة:**
- Carousel صور مع Auto-play
- عداد الصور
- زر مفضلة بـ Animation
- 4 Badges (مميز، موثق، جديد، Google)
- السعر بتنسيق K/M
- تفاصيل: غرف، حمامات، مساحة، موقف

### **4. صفحة التفاصيل:**
- SliverAppBar مع معرض صور
- قسم السعر بارز
- العنوان + الموقع + المشاهدات
- معلومات سريعة في Container
- 3 Tabs: تفاصيل، موقع، تواصل
- Bottom Bar ثابت

### **5. الفلاتر:**
- DraggableScrollableSheet
- 10+ فلاتر مختلفة
- Range Slider للسعر
- Selectors للغرف
- Checkboxes للمميزات
- زر تطبيق بارز

---

## 📞 التواصل والدعم

### **الأزرار الموجودة:**
- 📞 **اتصال هاتفي** - يفتح تطبيق الهاتف
- 💬 **واتساب** - يفتح WhatsApp
- 🗺️ **الاتجاهات** - يفتح Google Maps
- 📋 **نسخ الإحداثيات** - ينسخ Lat, Long

> **ملاحظة:** قم بتعديل أرقام الهواتف في الملفات:
> - `professional_listing_details_screen.dart`
> - استبدل `+9647XXXXXXXXX` برقم حقيقي

---

## 🌍 Google Maps API

### **للحصول على API Key:**

1. اذهب إلى: https://console.cloud.google.com/
2. أنشئ مشروع جديد أو استخدم موجود
3. فعّل **Maps SDK for Android/iOS**
4. احصل على API Key

### **أضف الـ Key:**

**Android:**
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<manifest>
    <application>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_API_KEY_HERE"/>
    </application>
</manifest>
```

**iOS:**
```xml
<!-- ios/Runner/AppDelegate.swift -->
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

---

## 💡 نصائح الاستخدام

### **1. الخطوط:**
- أول مرة تحتاج إنترنت لتحميل Cairo Font
- بعدها يتم التخزين المؤقت

### **2. الصور:**
- الصور من Unsplash (تحتاج إنترنت)
- استبدلها بصور خاصة بك في Firebase Storage

### **3. البيانات:**
- البيانات التجريبية في `assets/seed_data.json`
- استوردها مرة واحدة فقط
- عدّل البيانات حسب حاجتك

### **4. الثيم:**
- لتغيير الثيم، استخدم:
```dart
ref.read(themeModeProvider.notifier).state = ThemeMode.dark;
```

### **5. الفلاتر:**
- الفلاتر تحفظ في State
- للمسح: اضغط "مسح الكل"

---

## 🐛 استكشاف الأخطاء

### **المشكلة:** لا توجد بيانات
**الحل:** استورد seed_data.json

### **المشكلة:** الخريطة لا تعمل
**الحل:** أضف Google Maps API Key

### **المشكلة:** الخط لا يظهر بشكل صحيح
**الحل:** تأكد من الإنترنت أو أضف الخط محلياً

### **المشكلة:** الأنيميشنز بطيئة
**الحل:** قد يكون جهازك بحاجة لتحسين الأداء

---

## 📈 الأداء

### **التحسينات المطبقة:**
- ✅ Cached Network Images
- ✅ Lazy Loading للقوائم
- ✅ Optimize Build للإنتاج
- ✅ Shimmer Effects للتحميل
- ✅ Debouncing للبحث

### **للبناء للإنتاج:**
```bash
# Android (APK)
flutter build apk --release

# Android (App Bundle)
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## 📚 الموارد

### **الوثائق:**
- [PROFESSIONAL_DESIGN_GUIDE.md](./PROFESSIONAL_DESIGN_GUIDE.md) - دليل التصميم الكامل
- [Flutter Documentation](https://docs.flutter.dev/)
- [Material 3 Design](https://m3.material.io/)
- [Firebase for Flutter](https://firebase.google.com/docs/flutter/setup)

### **الـ Packages:**
- [google_fonts](https://pub.dev/packages/google_fonts)
- [flutter_animate](https://pub.dev/packages/flutter_animate)
- [google_maps_flutter](https://pub.dev/packages/google_maps_flutter)
- [carousel_slider](https://pub.dev/packages/carousel_slider)

---

## 🤝 المساهمة

هذا التطبيق تم تطويره بمعايير احترافية عالية.
لأي تحسينات أو اقتراحات، يُرجى:
1. Fork المشروع
2. إنشاء Branch جديد
3. Commit التغييرات
4. فتح Pull Request

---

## 📄 الترخيص

هذا المشروع خاص بـ **دار Y**.
جميع الحقوق محفوظة © 2025

---

## 🎉 شكر خاص

**تم التصميم والتطوير بكل حب ❤️ لجعل تطبيق دار Y الأفضل في العراق!**

<div align="center">

### 🏡 **دار Y - بيتك بين يديك** 🏡

[![Flutter](https://img.shields.io/badge/Made%20with-Flutter-blue)](https://flutter.dev)
[![Material 3](https://img.shields.io/badge/Design-Material%203-brightgreen)](https://m3.material.io/)
[![Firebase](https://img.shields.io/badge/Backend-Firebase-orange)](https://firebase.google.com/)

</div>

