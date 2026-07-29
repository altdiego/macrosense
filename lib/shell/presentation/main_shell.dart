import 'package:flutter/material.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../features/food/presentation/diary_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _dashboardKey = GlobalKey<DashboardScreenState>();
  final _diaryKey = GlobalKey<DiaryScreenState>();
  final _statsKey = GlobalKey<StatsScreenState>();
  final _profileKey = GlobalKey<ProfileScreenState>();

  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        _dashboardKey.currentState?.load(silent: true);
      case 1:
        _diaryKey.currentState?.reload();
      case 2:
        _statsKey.currentState?.load();
      case 3:
        _profileKey.currentState?.load(silent: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          DashboardScreen(key: _dashboardKey),
          DiaryScreen(key: _diaryKey),
          StatsScreen(key: _statsKey),
          ProfileScreen(key: _profileKey),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabChanged,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: Theme.of(context).colorScheme.outline),
            selectedIcon: const Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined, color: Theme.of(context).colorScheme.outline),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: 'Diario',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined, color: Theme.of(context).colorScheme.outline),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, color: Theme.of(context).colorScheme.outline),
            selectedIcon: const Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}