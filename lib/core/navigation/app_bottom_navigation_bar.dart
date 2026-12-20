import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({required this.selectedIndex, super.key});

  final int selectedIndex;

  static const destinations = <AppNavigationDestination>[
    AppNavigationDestination(
      'Projects',
      AppRoutes.home,
      Icons.folder_outlined,
      Icons.folder,
    ),
    AppNavigationDestination(
      'Connect',
      AppRoutes.connections,
      Icons.cable_outlined,
      Icons.cable,
    ),
    AppNavigationDestination(
      'Camera',
      AppRoutes.camera,
      Icons.camera_alt_outlined,
      Icons.camera_alt,
    ),
    AppNavigationDestination(
      'Code',
      AppRoutes.codeLibrary,
      Icons.code_outlined,
      Icons.code,
    ),
    AppNavigationDestination(
      'Settings',
      AppRoutes.settings,
      Icons.settings_outlined,
      Icons.settings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return NavigationBar(
      selectedIndex: selectedIndex,
      animationDuration: const Duration(milliseconds: 250),
      labelBehavior: width < 380
          ? NavigationDestinationLabelBehavior.onlyShowSelected
          : NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (index) {
        context.go(destinations[index].location);
      },
      destinations: [
        for (final destination in destinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: destination.label,
          ),
      ],
    );
  }
}

class AppNavigationRail extends StatelessWidget {
  const AppNavigationRail({required this.selectedIndex, super.key});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      labelType: NavigationRailLabelType.all,
      onDestinationSelected: (index) {
        context.go(AppBottomNavigationBar.destinations[index].location);
      },
      destinations: [
        for (final destination in AppBottomNavigationBar.destinations)
          NavigationRailDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: Text(destination.label),
          ),
      ],
    );
  }
}

class AppNavigationDestination {
  const AppNavigationDestination(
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
