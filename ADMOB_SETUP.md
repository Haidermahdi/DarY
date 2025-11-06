# 📢 إعداد AdMob للإعلانات

## ✅ المشكلة التي تم حلها

**الخطأ السابق:**
```
Missing application ID. AdMob publishers should follow the instructions
to add a valid App ID inside the AndroidManifest.
```

**السبب:**
التطبيق كان يستخدم مكتبة `google_mobile_ads` لكن بدون AdMob App ID في AndroidManifest.xml، مما كان يسبب توقف التطبيق فوراً عند الفتح.

## ✅ الحل المطبق

تم إضافة **Test AdMob App ID** إلى `AndroidManifest.xml`:

```xml
<!-- AdMob App ID (Test ID for Development) -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-3940256099942544~3347511713"/>
```

هذا Test ID من Google، آمن للاستخدام في التطوير والاختبار.

## 📱 الوضع الحالي

**التطبيق الآن يعمل بشكل صحيح مع:**
- ✨ جميع الشاشات والميزات
- 📢 Promo Slider (الإعلانات الترويجية من assets/ads/promos.json)
- 🧪 AdMob Test IDs (جاهز للاختبار لاحقاً)

**ملاحظة:** 
- الإعلانات الحالية هي **Promo Slider** فقط (من JSON محلي)
- AdMob معطل حالياً في `lib/app/ad_config.dart`:
  ```dart
  static const AdMode mode = AdMode.promoSlider;
  ```

## 🚀 لتفعيل إعلانات AdMob الحقيقية لاحقاً

### الخطوة 1: إنشاء حساب AdMob

1. اذهب إلى [AdMob Console](https://apps.admob.com/)
2. سجل دخول بحساب Google
3. أنشئ تطبيق جديد
4. احصل على **App ID** الخاص بك

### الخطوة 2: استبدال Test ID بـ Real ID

في `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- استبدل هذا -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-3940256099942544~3347511713"/>

<!-- بـ App ID الحقيقي -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY"/>
```

### الخطوة 3: تفعيل AdMob في التطبيق

في `lib/app/ad_config.dart`:

```dart
// غيّر من
static const AdMode mode = AdMode.promoSlider;

// إلى
static const AdMode mode = AdMode.admobBanner;
```

### الخطوة 4: إضافة Ad Unit IDs

في `lib/ads/ad_slot.dart`، ستحتاج لإضافة Banner Ad Unit ID الخاص بك من AdMob Console.

## 💰 معلومات مهمة عن AdMob

### الحصص المجانية:
- **مجاني تماماً** للناشرين
- أنت تربح من كل نقرة/عرض للإعلان
- لا توجد رسوم شهرية أو تكاليف تشغيل

### الشروط:
- حساب Google
- تطبيق منشور على Play Store (للربح الحقيقي)
- سياسة خصوصية واضحة

### متوسط الأرباح (تقديري):
- Banner Ad: $0.10 - $1.00 لكل 1000 مشاهدة
- Interstitial Ad: $1.00 - $5.00 لكل 1000 مشاهدة
- Rewarded Ad: $3.00 - $10.00 لكل 1000 مشاهدة

## 🎯 التوصية الحالية

**للتطوير والاختبار:**
- استمر باستخدام Promo Slider الحالي ✅
- Test AdMob ID موجود ويعمل ✅

**للإنتاج والنشر:**
1. أنشئ حساب AdMob
2. احصل على Real App ID
3. استبدله في AndroidManifest.xml
4. فعّل AdMob في ad_config.dart
5. اختبر الإعلانات قبل النشر

## 📞 المساعدة

إذا احتجت مساعدة في:
- إعداد حساب AdMob
- إضافة أنواع إعلانات أخرى (Interstitial, Rewarded)
- تحسين موضع الإعلانات
- زيادة الأرباح

فقط اطلب! 🚀

---

**الخلاصة:** التطبيق الآن يعمل 100% بدون أخطاء! ✨

