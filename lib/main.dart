import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'services/notifications_service.dart';
import 'core/theme/theme_controller.dart';
import 'core/localization/locale_controller.dart';
import 'core/di/injection.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/favorites_provider.dart';

/// 🚀 Main Entry Point
/// Initializes Firebase, DI, and runs the app
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (parallel with other operations)
  final firebaseInit = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  
  // Setup Dependency Injection (parallel with Firebase)
  final diSetup = setupDependencyInjection();
  
  // Wait for both Firebase and DI to complete
  await Future.wait([firebaseInit, diSetup]);
  
  // Get controllers from DI
  final themeController = getIt<ThemeController>();
  final localeController = getIt<LocaleController>();
  
  // Initialize locale (already initialized in DI, just ensure ready)
  // No need to re-initialize, it's already done in DI
  
  // Initialize auth (auto-login) - non-blocking
  final authProvider = AuthProvider();
  
  // Initialize notifications in background (lazy loading)
  NotificationsService().initialize().catchError((e) {
    debugPrint('⚠️ Notifications initialization failed: $e');
  });
  
  // ضبط كاش الصور لتقليل استهلاك الذاكرة
  PaintingBinding.instance.imageCache.maximumSize = 100; // عدد الصور
  PaintingBinding.instance.imageCache.maximumSizeBytes = 120 << 20; // ~120 MB

  runApp(
    ProviderScope(
      child: provider.MultiProvider(
        providers: [
          provider.ChangeNotifierProvider<ThemeController>.value(
            value: themeController,
          ),
          provider.ChangeNotifierProvider<LocaleController>.value(
            value: localeController,
          ),
          provider.ChangeNotifierProvider<AuthProvider>.value(
            value: authProvider,
          ),
          // Favorites Provider - depends on Auth
          provider.ChangeNotifierProxyProvider<AuthProvider, FavoritesProvider?>(
            create: (context) => null,
            update: (context, auth, previous) {
              if (auth.isLoggedIn && auth.userId.isNotEmpty) {
                return FavoritesProvider(userId: auth.userId);
              }
              return null;
            },
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );

  // تأجيل أي تهيئة ثقيلة لما بعد الإطار الأول
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    // يمكن إضافة تهيئة إضافية هنا إذا لزم الأمر
    debugPrint('✅ App frame rendered, heavy initialization can proceed');
  });
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeController = provider.Provider.of<ThemeController>(context);
    final localeController = provider.Provider.of<LocaleController>(context);

    return MaterialApp.router(
      title: 'داري | DarY',
      debugShowCheckedModeBanner: false,
      
      // 🎨 Themes
      theme: daryLightTheme,
      darkTheme: daryDarkTheme,
      themeMode: themeController.themeMode,
      
      // 🌍 Localization
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar'), // Arabic
        Locale('en'), // English
      ],
      locale: localeController.locale,
      localeResolutionCallback: (locale, supportedLocales) {
        // Check if the current locale is supported
        for (var supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }
        // Return Arabic as default
        return const Locale('ar');
      },
      
      // 🧭 Routing
      routerConfig: router,
      
      // RTL/LTR Support
      builder: (context, child) {
        return Directionality(
          textDirection: localeController.textDirection,
          child: child!,
        );
      },
    );
  }
}

