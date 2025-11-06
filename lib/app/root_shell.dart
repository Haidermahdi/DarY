import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/world_class_home_screen.dart';
import '../features/agencies/agencies_screen.dart';
import '../features/profile/favorites_screen.dart';
import '../features/profile/profile_screen.dart';
import '../widgets/world_class_bottom_nav.dart';
import 'advanced_theme.dart';

/// 🏗️ Root Shell with IndexedStack
/// Maintains state across tab navigation

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    WorldClassHomeScreen(),
    AgenciesScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ];

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: WorldClassBottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/listing/new'),
              icon: const Icon(Icons.add_home_rounded),
              label: const Text('أضف عقارك'),
              backgroundColor: DarYAdvancedColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
            )
          : null,
    );
  }
}

