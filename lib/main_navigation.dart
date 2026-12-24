import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/garage/garage_screen.dart';
import 'features/history/history_screen.dart';
import 'features/map/map_screen.dart';
import 'features/track/track_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  final List<Widget> _pages = const [
    TrackScreen(),
    MapScreen(),
    GarageScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.border)),
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: AppTheme.surface,
          indicatorColor: AppTheme.primary.withValues(alpha: 0.16),
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined, color: AppTheme.textMuted),
              selectedIcon: Icon(Icons.explore, color: AppTheme.primary),
              label: 'Track',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined, color: AppTheme.textMuted),
              selectedIcon: Icon(Icons.map, color: AppTheme.primary),
              label: 'Peta',
            ),
            NavigationDestination(
              icon: Icon(Icons.two_wheeler_outlined, color: AppTheme.textMuted),
              selectedIcon: Icon(Icons.two_wheeler, color: AppTheme.primary),
              label: 'Garasi',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined, color: AppTheme.textMuted),
              selectedIcon: Icon(Icons.history, color: AppTheme.primary),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
    );
  }
}