# 🔧 حل مشاكل التطبيق

## المشكلة الحالية
التطبيق يتم تثبيته على الجهاز لكن لا يفتح.

## الخطوات التي تم تنفيذها

### 1. ✅ تنظيف المشروع
```bash
flutter clean
```

### 2. ✅ حذف التطبيق القديم من الجهاز
```bash
flutter install -d 1263770497006891 --uninstall-only
```

### 3. ✅ إعادة تحميل الحزم
```bash
flutter pub get
```

### 4. 🔄 إعادة البناء والتثبيت
```bash
flutter run -d 1263770497006891
```

## الأسباب المحتملة للمشكلة

### 1. مشكلة Firebase
إذا كان Firebase غير مُعَد بشكل صحيح، قد يتوقف التطبيق عند البدء.

**الحل:**
- تحقق من وجود ملف `google-services.json` في `android/app/`
- تأكد من أن Firebase مُعَد بشكل صحيح في console

### 2. مشكلة الأذونات
التطبيق يحتاج إلى أذونات معينة (الموقع، التخزين، إلخ).

**الحل:**
- افتح إعدادات التطبيق على الجهاز
- امنح جميع الأذونات المطلوبة

### 3. مشكلة Google Maps API Key
إذا حاول التطبيق فتح الخريطة بدون API Key صالح.

**الحل:**
- تم تعطيل الخريطة مؤقتاً
- راجع ملف `GOOGLE_MAPS_SETUP.md` لإضافة API Key

### 4. مشكلة في البيانات (Assets)
إذا كانت ملفات البيانات مفقودة أو تالفة.

**الحل:**
```bash
# تحقق من وجود الملفات
ls assets/advanced_properties.json
ls assets/ads/promos.json
```

## 🔍 التحقق من الأخطاء

### طريقة 1: تشغيل مع Verbose
```bash
flutter run -d 1263770497006891 --verbose
```

### طريقة 2: قراءة Logcat
```bash
# في terminal منفصل
adb logcat | Select-String -Pattern "flutter|DarY"
```

### طريقة 3: التحقق من Device Logs
```bash
flutter logs -d 1263770497006891
```

## ⚡ حل سريع

إذا استمرت المشكلة، جرب:

```bash
# 1. حذف كل شيء
flutter clean
Remove-Item -Recurse -Force build

# 2. إعادة التثبيت
flutter pub get
flutter run -d 1263770497006891 --release
```

## 📱 اختبار بسيط

لاختبار ما إذا كانت المشكلة من الكود أو البيئة:

1. أنشئ مشروع Flutter جديد بسيط
2. شغّله على نفس الجهاز
3. إذا اشتغل = المشكلة في الكود
4. إذا لم يشتغل = المشكلة في البيئة/الجهاز

## 🆘 إذا لم ينفع شيء

1. أرسل لي آخر 50 سطر من output الـ `flutter run`
2. أرسل لي أي رسائل خطأ تظهر في console
3. جرب تشغيل التطبيق على محاكي (emulator) بدلاً من الجهاز الحقيقي

---

**ملاحظة:** التطبيق الآن قيد البناء، انتظر حتى ترى رسالة:
```
✓ Built build\app\outputs\flutter-apk\app-debug.apk
Installing build\app\outputs\flutter-apk\app-debug.apk...
```

ثم جرب فتح التطبيق من جهازك.

