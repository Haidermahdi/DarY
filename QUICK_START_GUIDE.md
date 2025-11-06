# 🚀 DarY | داري - Quick Start Guide
## دليل البدء السريع

**Welcome to DarY!** This guide will get you up and running in minutes.

---

## ⚡ 5-Minute Setup

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run the App
```bash
flutter run
```

**That's it!** The app will auto-login and you're ready to explore.

---

## 🧪 Testing the App

### Login Credentials
The app **auto-logs in** with:
- **Email:** `user@dary.app`
- **Password:** `123456`

*(No manual login required!)*

---

### ✅ Features to Test

#### 🏠 Home Screen
1. **Browse Properties** - Scroll through 20 demo listings
2. **Search** - Tap search bar and type (e.g., "شقة")
3. **Filters** - Tap filter icon → Apply filters
4. **Property Card** - Tap any property to see details

#### 🔍 Filters
1. **Open Filters** - Tap filter icon in search bar
2. **Try Different Filters:**
   - Property Type: Select "شقة" (Apartment)
   - Price Range: Adjust sliders
   - Bedrooms: Select "3 غرف"
   - Sort: Choose "الأحدث" (Newest)
3. **Apply** - See filtered results
4. **Reset** - Clear all filters

#### 🏠 Property Details
1. **Tap Any Property** - Watch Hero animation
2. **Swipe Images** - Auto-play carousel
3. **Switch Tabs** - Details / Map / Contact
4. **View Amenities** - Scroll down to see grid
5. **Similar Properties** - Horizontal scroll at bottom
6. **Quick Chat** - Tap "محادثة سريعة" button

#### 💬 Chat System
1. **Start Chat** - Tap "Quick Chat" in property details
2. **Send Message** - Type and send
3. **View in Profile** - Profile → محادثاتي
4. **Real-time Updates** - Open two emulators and chat!

#### 👤 Profile
1. **Open Profile** - Bottom nav → Profile icon
2. **Edit Profile** - Tap "تعديل الملف الشخصي"
   - Change name
   - Upload photo (from gallery)
   - Save
3. **My Chats** - View conversation list
4. **My Properties** - See user listings
5. **Settings** - Change theme/language

#### 🌍 Language & Theme
1. **Settings** - Profile → الإعدادات
2. **Change Language:**
   - Tap "العربية" or "English"
   - Watch instant UI update
3. **Toggle Theme:**
   - Tap "المظهر" (Appearance)
   - Choose Light / Dark / System

---

## 📱 Test on Real Device

### Android
```bash
flutter run -d <device-id>
```

### iOS
```bash
flutter run -d <device-id>
```

**Find Device ID:**
```bash
flutter devices
```

---

## 🎨 Customize App Icon

### 1. Create Logo
Create two PNG files (1024x1024px):
- `dary_logo.png` - Full logo with background
- `dary_logo_foreground.png` - Transparent foreground

### 2. Place in Assets
Put files in: `assets/branding/`

### 3. Generate Icons
```bash
flutter pub run flutter_launcher_icons
```

### 4. Rebuild App
```bash
flutter clean
flutter pub get
flutter run
```

**See `assets/branding/README.md` for design guidelines.**

---

## 🔥 Firebase Setup (Optional)

The app works with demo data by default. To connect Firebase:

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create new project
3. Add Android/iOS apps

### 2. Download Config Files
- **Android:** `google-services.json` → `android/app/`
- **iOS:** `GoogleService-Info.plist` → `ios/Runner/`

### 3. Enable Services
- Authentication → Email/Password
- Firestore Database
- Firebase Storage
- Cloud Messaging

### 4. Update Security Rules
```javascript
// Firestore Rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null;
    }
    match /properties/{propertyId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    match /conversations/{conversationId} {
      allow read, write: if request.auth != null 
        && request.auth.uid in resource.data.participants;
    }
  }
}
```

---

## 📊 Performance Testing

### Profile Mode (Recommended)
```bash
flutter run --profile
```

**Check for:**
- Smooth scrolling (60fps)
- Fast image loading
- No jank or stuttering
- TTFI < 1200ms

### Performance Overlay
Enable in app settings or:
```dart
MaterialApp(
  showPerformanceOverlay: true,
  ...
)
```

---

## 🐛 Troubleshooting

### Issue: "Waiting for another flutter command"
```bash
killall -9 dart
flutter clean
flutter pub get
flutter run
```

### Issue: Build fails
```bash
flutter clean
flutter pub get
flutter pub upgrade
flutter run
```

### Issue: Images not loading
- Check internet connection
- Clear cache: `flutter clean`
- Restart app

### Issue: "User not logged in"
- Auto-login should handle this
- If persists, check `lib/services/auth_service.dart`

### Issue: Language not switching
- Restart app after language change
- Check `lib/core/localization/locale_controller.dart`

---

## 📚 Documentation

- **Full Feature List:** `FINAL_COMPLETION_REPORT.md`
- **Development Status:** `WORLD_CLASS_REDESIGN_STATUS.md`
- **Troubleshooting:** `TROUBLESHOOTING.md`
- **Google Maps Setup:** `GOOGLE_MAPS_SETUP.md`
- **AdMob Setup:** `ADMOB_SETUP.md`

---

## 🎯 Quick Test Checklist

- [ ] App opens without errors
- [ ] Home screen loads with properties
- [ ] Search works
- [ ] Filters apply correctly
- [ ] Property details open
- [ ] Hero animation smooth
- [ ] Chat sends messages
- [ ] Profile edits save
- [ ] Language switches work
- [ ] Theme toggles work
- [ ] Scrolling is smooth
- [ ] Images load fast

---

## 🚀 Build for Release

### Android APK
```bash
flutter build apk --release
```
**Output:** `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (Google Play)
```bash
flutter build appbundle --release
```
**Output:** `build/app/outputs/bundle/release/app-release.aab`

### iOS
```bash
flutter build ios --release
```

---

## 🎉 You're All Set!

**DarY is ready to use!** Explore all features and enjoy the world-class experience.

### Need Help?
- Check documentation files
- Review code comments
- Contact development team

---

## 📞 Demo Credentials

**Default Auto-Login:**
```
Email: user@dary.app
Password: 123456
```

**Test Data:**
- 20 demo properties in `assets/advanced_properties.json`
- Variety of types, prices, and locations
- Unsplash placeholder images

---

**Happy Testing! 🎉**

*DarY | داري - Your Home Starts Here*
