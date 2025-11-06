# 🏠 DarY | داري - Professional Real Estate Platform

<div align="center">

![DarY Logo](assets/branding/dary_logo.png)

**A world-class real estate platform for Iraq**

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?logo=firebase)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

[Features](#features) • [Screenshots](#screenshots) • [Installation](#installation) • [Documentation](#documentation)

</div>

---

## ✨ Features

### Core Functionality
- 🔐 **Auto-Login Demo Mode** - Instant access with `user@dary.app / 123456`
- 🌍 **Multi-Language** - Arabic (RTL) + English (LTR) with instant switching
- ❤️ **Smart Favorites** - Optimistic updates, persists across sessions
- 💬 **Real-Time Chat** - Direct messaging between buyers and sellers
- 🔍 **Advanced Filters** - Price, type, rooms, area, region, and more
- 🗺️ **Map Integration** - Google Maps for precise locations
- 🎨 **Material 3 Design** - Modern, elegant UI inspired by Airbnb/Bayut
- ⚡ **60fps Performance** - Smooth scrolling, instant interactions

### Technical Highlights
- **Clean Architecture** with Dependency Injection (get_it)
- **MVVM Pattern** with Provider + Riverpod
- **Firebase Backend** (Auth, Firestore, Storage, Functions)
- **Optimized Performance** - Cached images, RepaintBoundary, SliverList
- **Cloud Functions** - Auto-generate thumbnails, keywords, notifications
- **Comprehensive Security** - Firestore rules with role-based access

---

## 📱 Screenshots

| Home Screen | Property Details | Chat | Profile |
|------------|-----------------|------|---------|
| ![Home](docs/screenshots/home.png) | ![Details](docs/screenshots/details.png) | ![Chat](docs/screenshots/chat.png) | ![Profile](docs/screenshots/profile.png) |

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.0+
- Firebase CLI
- Android Studio / Xcode
- Node.js 18+ (for Cloud Functions)

### Installation

```bash
# 1. Clone repository
git clone https://github.com/your-org/dary.git
cd dary

# 2. Install dependencies
flutter pub get

# 3. Generate localizations
flutter gen-l10n

# 4. Run app
flutter run
```

### Firebase Setup

```bash
# 1. Login to Firebase
firebase login

# 2. Deploy indexes and rules
firebase deploy --only firestore:indexes,firestore:rules

# 3. Deploy Cloud Functions
cd functions
npm install
npm run build
cd ..
firebase deploy --only functions
```

---

## 📖 Documentation

Comprehensive docs available in [`docs/`](docs/):

- [Implementation Summary](docs/IMPLEMENTATION_SUMMARY.md) - Full feature list, architecture, file structure
- [Performance Report](docs/PERF_REPORT.md) - Optimizations, metrics, benchmarks
- [Firebase Deployment](docs/FIREBASE_DEPLOYMENT.md) - Step-by-step deployment guide

---

## 🏗️ Architecture

```
lib/
├── core/                    # Core utilities, DI, errors
├── data/                    # Repositories, data sources
├── domain/                  # Entities, use cases
├── services/                # Auth, Firestore, Storage
├── providers/               # State management (Provider/Riverpod)
├── features/                # Feature modules
│   ├── auth/
│   ├── listings/
│   ├── profile/
│   ├── chat/
│   ├── filters/
│   └── map/
├── widgets/                 # Reusable widgets
├── l10n/                    # Localization (AR/EN)
└── main.dart
```

---

## 🔥 Firebase Structure

### Collections
- **users** - User profiles, favorites, settings
- **properties** - Real estate listings with full details
- **conversations** - Chat conversations between users
- **messages** - Real-time messages (subcollection)

### Cloud Functions
- `storageOnImageUpload` - Generate thumbnails (600px, 1200px)
- `firestoreOnPropertyCreated` - Auto-generate search keywords
- `firestoreOnMessageCreated` - Update conversation timestamps
- `authOnUserCreated` - Initialize user documents

---

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Performance Profiling
```bash
flutter run --profile -d <device_id>
# Open DevTools > Performance
```

### Expected Metrics
- **TTFI:** ≤ 1200ms
- **Scrolling:** 58-60fps
- **Memory:** ~85MB

---

## 📦 Dependencies

### Core
- `flutter_riverpod` - State management
- `provider` - Dependency injection
- `get_it` - Service locator
- `go_router` - Navigation with deep links

### UI
- `cached_network_image` - Efficient image loading
- `carousel_slider` - Image galleries
- `flutter_animate` - Micro-animations
- `shimmer` - Loading effects
- `google_fonts` - Cairo, Noto Sans Arabic

### Firebase
- `firebase_core`, `firebase_auth`, `cloud_firestore`
- `firebase_storage`, `firebase_analytics`

### Utilities
- `intl` - Formatting, localization
- `shared_preferences` - Local storage
- `url_launcher` - External links (WhatsApp, Maps)
- `image_picker` - Profile photos

---

## 🌟 Key Features Detail

### Auto-Login Demo Mode
```dart
Email: user@dary.app
Password: 123456
```
Automatically logs in if no Firebase user is found, ensuring seamless testing.

### Multi-Language Support
Instant language switching without app restart:
- Arabic (RTL) - Default
- English (LTR)

All texts from `.arb` files for easy translation.

### Smart Favorites
- **Optimistic Updates:** UI updates instantly before server confirmation
- **Persistent:** Stored in Firestore `users/{uid}.favorites`
- **Fallback:** Works offline with local demo data

### Real-Time Chat
- Firestore-powered real-time messaging
- Demo conversations auto-created for testing
- Message composer with send button
- Date separators and read receipts

---

## 🎨 Design System

### Colors
- **Primary:** #1E8449 (Luxury Green)
- **Accent:** #F4D03F (Soft Gold)
- **Background:** #F8F8F8
- **Surface:** #FFFFFF
- **Text:** #2C3E50, #7F8C8D, #95A5A6

### Typography
- **Arabic:** Cairo / Noto Sans Arabic
- **English:** Poppins
- Material 3 text styles

---

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👥 Team

- **Lead Developer:** DarY Development Team
- **UI/UX Design:** Inspired by Airbnb, Bayut, Zillow
- **Architecture:** Clean Architecture + MVVM

---

## 📞 Contact

- **Email:** contact@dary.app
- **Website:** [dary.app](https://dary.app)
- **Support:** [support@dary.app](mailto:support@dary.app)

---

<div align="center">

**Made with ❤️ in Iraq**

[⬆ Back to Top](#-dary--داري---professional-real-estate-platform)

</div>
