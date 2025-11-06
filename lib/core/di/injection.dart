import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart' show FirebaseStorageService;
import '../../features/chat/chat_service.dart';
import '../../data/property_repository.dart';
import '../../repositories/auth_repo.dart';
import '../../repositories/listings_repo.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/theme_controller.dart';

final getIt = GetIt.instance;

/// 🔧 Dependency Injection Setup
/// Initializes all services and repositories
Future<void> setupDependencyInjection() async {
  // Core - Shared Preferences (must be initialized first)
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPrefs);

  // Firebase Instances
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);

  // Services
  getIt.registerLazySingleton<AuthService>(
    () => AuthService(
      auth: getIt<FirebaseAuth>(),
      firestore: getIt<FirebaseFirestore>(),
    ),
  );

  getIt.registerLazySingleton<FirestoreService>(
    () => FirestoreService(),
  );

  getIt.registerLazySingleton<FirebaseStorageService>(
    () => FirebaseStorageService(),
  );

  getIt.registerLazySingleton<ChatService>(
    () => ChatService(),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepo(
      getIt<AuthService>(),
      getIt<FirestoreService>(),
    ),
  );

  getIt.registerLazySingleton<ListingsRepo>(
    () => ListingsRepo(
      getIt<FirestoreService>(),
    ),
  );

  getIt.registerLazySingleton<PropertyRepository>(
    () => PropertyRepository(),
  );

  // Controllers
  getIt.registerLazySingleton<ThemeController>(
    () => ThemeController(),
  );

  getIt.registerLazySingleton<LocaleController>(
    () => LocaleController(),
  );

  // Initialize controllers in parallel for faster startup
  await Future.wait([
    getIt<ThemeController>().initialize(),
    getIt<LocaleController>().initialize(),
  ]);
}

/// 🧹 Cleanup DI (for testing)
Future<void> resetDependencyInjection() async {
  await getIt.reset();
}

