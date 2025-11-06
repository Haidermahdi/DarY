# Firestore Indexes Required

## ملاحظات حول إنشاء فهارس Firestore

يجب إنشاء الفهارس التالية في Firebase Console لضمان عمل الاستعلامات بشكل صحيح.

### 1. Listings Collection Composite Index

**Collection:** `listings`

**Fields:**
- `city` (Ascending)
- `type` (Ascending)
- `price` (Ascending)
- `createdAt` (Descending)

**Query:**
```dart
query = query
  .where('city', isEqualTo: city)
  .where('type', isEqualTo: type)
  .where('status', isEqualTo: 'active')
  .orderBy('price', descending: false)
  .orderBy('createdAt', descending: true);
```

**ملاحظة:** قد تحتاج فهارس إضافية حسب الفلاتر المستخدمة:
- `city + type + createdAt`
- `city + propertyType + createdAt`
- `type + price + createdAt`

### 2. Requests Collection Composite Index

**Collection:** `requests`

**Fields:**
- `city` (Ascending)
- `intent` (Ascending)
- `createdAt` (Descending)

**Query:**
```dart
query = query
  .where('city', isEqualTo: city)
  .where('intent', isEqualTo: intent)
  .where('status', isEqualTo: 'open')
  .orderBy('createdAt', descending: true);
```

### 3. كيفية إنشاء الفهارس

1. افتح Firebase Console
2. انتقل إلى Firestore Database
3. اختر تبويب "Indexes"
4. اضغط "Create Index"
5. اختر Collection وحدد الحقول المطلوبة
6. انتظر حتى يتم إنشاء الفهرس (قد يستغرق دقائق)

**أو** استخدم رابط الخطأ الذي يظهر في Console عند تشغيل الاستعلام مباشرة.

### 4. فهارس إضافية مطلوبة

- `listings: status + createdAt`
- `listings: ownerId + createdAt`
- `threads: participants (array-contains) + lastMessageAt`

