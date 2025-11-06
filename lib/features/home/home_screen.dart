import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../listings/screens/professional_listings_screen.dart';
import '../requests/screens/requests_screen.dart';
import '../chat/screens/inbox_screen.dart';
import '../profile/profile_screen.dart';
import 'animated_bottom_nav.dart';
import '../../app/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ProfessionalListingsScreen(),
    const RequestsScreen(),
    const InboxScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.03, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              )),
              child: child,
            ),
          );
        },
        child: Container(
          key: ValueKey<int>(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: AnimatedBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/listing/new'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إعلان جديد'),
              backgroundColor: DarYColors.primary,
              foregroundColor: Colors.white,
            )
                .animate()
                .fadeIn(delay: 300.ms)
                .scale(
                  begin: const Offset(0.8, 0.8),
                  curve: Curves.elasticOut,
                )
                .shake(hz: 2, curve: Curves.easeInOutCubic)
          : null,
    );
  }
}

