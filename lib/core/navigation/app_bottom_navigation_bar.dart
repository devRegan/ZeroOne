import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({required this.selectedIndex, super.key});

  final int selectedIndex;

  static const _destinations = <_Destination>[
    _Destination(
      'Projects',
      AppRoutes.home,
      Icons.folder_outlined,
      Icons.folder,
    ),
    _Destination(
      'Connect',
      AppRoutes.connections,
      Icons.cable_outlined,
      Icons.cable,
    ),
    _Destination(
      'Camera',
      AppRoutes.camera,
      Icons.camera_alt_outlined,
      Icons.camera_alt,
    ),
    _Destination(
      'Code',
      AppRoutes.codeLibrary,
      Icons.code_outlined,
      Icons.code,
    ),
    _Destination(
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
        context.go(_destinations[index].location);
      },
      destinations: [
        for (final destination in _destinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: destination.label,
          ),
      ],
    );
  }
}

class _Destination {
  const _Destination(this.label, this.location, this.icon, this.selectedIcon);

  final String label;
  final String location;
  final IconData icon;
  final IconData selectedIcon;
}
