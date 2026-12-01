import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'brand_logo.dart';

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    required this.role,
    required this.location,
    required this.child,
    super.key,
  });

  final String role;
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 600) {
        return Scaffold(
          body: child,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex(_destinations, location),
            onDestinationSelected: (index) =>
                _select(context, _destinations[index]),
            destinations: [
              for (final destination in _destinations)
                NavigationDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: destination.label,
                ),
            ],
          ),
        );
      }

      final extended = constraints.maxWidth >= 1024;
      final destinations = extended && role == 'ADMIN'
          ? _adminDestinations
          : _destinations;
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: extended ? 250 : 88,
              color: const Color(0xFF002552),
              child: Column(
                children: [
                  if (extended)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: BrandLogo(width: 218, height: 186),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: BrandLogo(width: 70, height: 60),
                    ),
                  Expanded(
                    child: NavigationRail(
                      extended: extended,
                      backgroundColor: const Color(0xFF002552),
                      selectedIndex: _selectedIndex(destinations, location),
                      onDestinationSelected: (index) =>
                          _select(context, destinations[index]),
                      destinations: [
                        for (final destination in destinations)
                          NavigationRailDestination(
                            icon: Icon(destination.icon),
                            selectedIcon: Icon(destination.selectedIcon),
                            label: Text(destination.label),
                          ),
                      ],
                      unselectedIconTheme: const IconThemeData(
                        color: Color(0xFFB8C6D9),
                      ),
                      selectedIconTheme: const IconThemeData(
                        color: Color(0xFF67FCC6),
                      ),
                      unselectedLabelTextStyle: const TextStyle(
                        color: Color(0xFFB8C6D9),
                      ),
                      selectedLabelTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      useIndicator: true,
                      indicatorColor: const Color(0xFF123B72),
                    ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    },
  );

  List<_NavigationDestination> get _destinations => switch (role) {
    'ADMIN' => _adminDestinations.take(4).toList(growable: false),
    'REFEREE' => _refereeDestinations,
    _ => _userDestinations,
  };

  static const _userDestinations = <_NavigationDestination>[
    _NavigationDestination('Нүүр', '/home', Icons.home_outlined, Icons.home),
    _NavigationDestination(
      'Хуваарь',
      '/schedule',
      Icons.calendar_month_outlined,
      Icons.calendar_month,
    ),
    _NavigationDestination(
      'Тэмцээн',
      '/tournaments',
      Icons.emoji_events_outlined,
      Icons.emoji_events,
    ),
    _NavigationDestination(
      'Үр дүн',
      '/standings',
      Icons.leaderboard_outlined,
      Icons.leaderboard,
    ),
    _NavigationDestination(
      'Профайл',
      '/profile',
      Icons.person_outline,
      Icons.person,
    ),
  ];

  static const _refereeDestinations = <_NavigationDestination>[
    _NavigationDestination(
      'Нүүр',
      '/referee-dashboard',
      Icons.home_outlined,
      Icons.home,
    ),
    _NavigationDestination(
      'Томилгоо',
      '/claim-match',
      Icons.assignment_outlined,
      Icons.assignment,
    ),
    _NavigationDestination(
      'Хуваарь',
      '/schedule',
      Icons.calendar_month_outlined,
      Icons.calendar_month,
    ),
    _NavigationDestination(
      'Үр дүн',
      '/standings',
      Icons.leaderboard_outlined,
      Icons.leaderboard,
    ),
    _NavigationDestination(
      'Профайл',
      '/profile',
      Icons.person_outline,
      Icons.person,
    ),
  ];

  static const _adminDestinations = <_NavigationDestination>[
    _NavigationDestination(
      'Самбар',
      '/admin-dashboard',
      Icons.dashboard_outlined,
      Icons.dashboard,
    ),
    _NavigationDestination(
      'Тэмцээн',
      '/tournaments',
      Icons.emoji_events_outlined,
      Icons.emoji_events,
    ),
    _NavigationDestination(
      'Хуваарь',
      '/schedule',
      Icons.calendar_month_outlined,
      Icons.calendar_month,
    ),
    _NavigationDestination(
      'Үр дүн',
      '/standings',
      Icons.leaderboard_outlined,
      Icons.leaderboard,
    ),
    _NavigationDestination(
      'Шүүгчид',
      '/referee-management',
      Icons.badge_outlined,
      Icons.badge,
    ),
    _NavigationDestination(
      'Зөрчил',
      '/offline-conflicts',
      Icons.warning_amber_outlined,
      Icons.warning_amber,
    ),
  ];

  static int _selectedIndex(
    List<_NavigationDestination> destinations,
    String location,
  ) {
    final exact = destinations.indexWhere(
      (destination) => destination.location == location,
    );
    if (exact >= 0) return exact;
    final parent = switch (location) {
      '/tournament-detail' => '/tournaments',
      '/match-score' || '/match-setup' || '/scoring-rules' => '/schedule',
      '/claim-match' => '/claim-match',
      _ => null,
    };
    final index = destinations.indexWhere(
      (destination) => destination.location == parent,
    );
    return index < 0 ? 0 : index;
  }

  static void _select(
    BuildContext context,
    _NavigationDestination destination,
  ) {
    context.go(destination.location);
  }
}

class _NavigationDestination {
  const _NavigationDestination(
    this.label,
    this.location,
    this.icon,
    this.selectedIcon,
  );

  final String label;
  final String location;
  final IconData icon;
  final IconData selectedIcon;
}
