import 'package:flutter/material.dart';

List<NavigationDestination> homeNavigationDestinations(bool isManager) {
  final destinations = <NavigationDestination>[
    const NavigationDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore_rounded),
      label: 'Catalog',
    ),
    const NavigationDestination(
      icon: Icon(Icons.search_outlined),
      selectedIcon: Icon(Icons.search_rounded),
      label: 'Search',
    ),
    const NavigationDestination(
      icon: Icon(Icons.notifications_outlined),
      selectedIcon: Icon(Icons.notifications_rounded),
      label: 'Alerts',
    ),
    const NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  ];

  if (isManager) {
    destinations.add(
      const NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard_rounded),
        label: 'Dashboard',
      ),
    );
  }

  return destinations;
}

int homeNavigationIndexForLocation(String location, {required bool isManager}) {
  switch (location) {
    case '/':
      return 0;
    case '/search':
      return 1;
    case '/notifications':
      return 2;
    case '/profile':
      return 3;
    case '/dashboard':
      return isManager ? 4 : 0;
    default:
      return 0;
  }
}
