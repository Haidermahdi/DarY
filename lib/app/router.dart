import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/screens/professional_login_screen.dart';
import '../features/auth/screens/phone_otp_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../screens/world_class_splash_screen.dart';
import 'root_shell.dart';
import '../features/listings/screens/professional_listing_details_screen.dart';
import '../features/listings/screens/new_listing_screen.dart';
import '../features/listings/screens/edit_listing_screen.dart';
import '../features/requests/screens/new_request_screen.dart';
import '../features/chat/screens/inbox_screen.dart';
import '../features/chat/screens/thread_screen.dart';
import '../features/chat/conversations_screen.dart';
import '../features/chat/chat_thread_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/favorites_screen.dart';
import '../features/profile/my_properties_screen.dart';
import '../features/profile/my_chats_screen.dart';
import '../features/profile/profile_edit_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/map/simple_map_screen.dart';
import '../features/agencies/agencies_screen.dart';
import '../features/agencies/agency_profile_screen.dart';
import '../features/agencies/brokers_list_screen.dart';
import '../features/compounds/compounds_list_screen.dart';
import '../features/compounds/compound_profile_screen.dart';
import '../features/market/market_screen.dart';
import '../features/agencies/request_property_screen.dart';
import '../repositories/auth_repo.dart';
import '../screens/migration_screen.dart';
import '../features/subscription/plans_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authRepoProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuthenticated = authState != null;
      final isAuthRoute = state.uri.path.startsWith('/auth');
      final isSplashRoute = state.uri.path == '/splash';
      final isOnboardingRoute = state.uri.path == '/onboarding';

      // Allow splash and onboarding without authentication
      if (isSplashRoute || isOnboardingRoute) {
        return null;
      }

      // Redirect unauthenticated users to login
      if (!isAuthenticated && !isAuthRoute) {
        return '/auth/login';
      }
      
      // Redirect authenticated users away from auth routes
      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const WorldClassSplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const ProfessionalLoginScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/auth/phone-otp',
        builder: (context, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          return PhoneOtpScreen(phoneNumber: phone);
        },
      ),
      GoRoute(
        path: '/auth/register',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const RegisterScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: animation.drive(
                  Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                      .chain(CurveTween(curve: Curves.easeInOut)),
                ),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const RootShell(),
      ),
      // Agencies routes
      GoRoute(
        path: '/agencies',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const AgenciesScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/agencies/brokers',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const BrokersListScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/agencies/compounds',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const CompoundsListScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/agencies/compounds/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: CompoundProfileScreen(compoundId: id),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/agencies/market',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const MarketScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/agencies/request-property',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const RequestPropertyScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/agencies/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: AgencyProfileScreen(agencyId: id),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/listing/new',
        builder: (context, state) => const NewListingScreen(),
      ),
      GoRoute(
        path: '/listing/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: ProfessionalListingDetailsScreen(listingId: id),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/listing/:id/edit',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return EditListingScreen(listingId: id);
        },
      ),
      GoRoute(
        path: '/map',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const SimpleMapScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/request/new',
        builder: (context, state) => const NewRequestScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const InboxScreen(),
      ),
      GoRoute(
        path: '/chat/thread/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ThreadScreen(threadId: id);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/profile/my-listings',
        builder: (context, state) => const MyPropertiesScreen(),
      ),
      GoRoute(
        path: '/profile/my-properties',
        builder: (context, state) => const MyPropertiesScreen(),
      ),
      GoRoute(
        path: '/profile/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/profile/my-chats',
        builder: (context, state) => const MyChatsScreen(),
      ),
      GoRoute(
        path: '/profile/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
        
        // Chat Routes
        GoRoute(
          path: '/conversations',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const ConversationsScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        GoRoute(
          path: '/chat/:id',
          pageBuilder: (context, state) {
            final conversationId = state.pathParameters['id']!;
            return CustomTransitionPage(
              key: state.pageKey,
              child: ChatThreadScreen(conversationId: conversationId),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: animation.drive(
                    Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                        .chain(CurveTween(curve: Curves.easeInOut)),
                  ),
                  child: child,
                );
              },
            );
          },
        ),
        GoRoute(
          path: '/my-conversations',
          pageBuilder: (context, state) => CustomTransitionPage(
            key: state.pageKey,
            child: const MyChatsScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        ),
        // Migration route (admin only - can be hidden later)
        GoRoute(
          path: '/migration',
          builder: (context, state) => const MigrationScreen(),
        ),
        // Plans route
        GoRoute(
          path: '/plans',
          builder: (context, state) => const PlansScreen(),
        ),
    ],
  );
});

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        // الذهاب لصفحة تسجيل الدخول
        context.go('/auth/login');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    const Color(0xFF1E8449),
                    const Color(0xFF145A32),
                  ]
                : [
                    const Color(0xFF1E8449),
                    const Color(0xFF28B463),
                  ],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo Container
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'دار',
                            style: theme.textTheme.displayLarge?.copyWith(
                              color: const Color(0xFF1E8449),
                              fontWeight: FontWeight.bold,
                              fontSize: 48,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // App Name
                      Text(
                        'داري',
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Tagline
                      Text(
                        'بيتك بين يديك',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 48),
                      // Loading Indicator
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white.withOpacity(0.8),
                          ),
                          strokeWidth: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختر مدينتك')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.go('/auth/login'),
          child: const Text('تخطي'),
        ),
      ),
    );
  }
}

