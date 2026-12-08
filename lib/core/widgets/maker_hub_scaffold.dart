import 'package:material_ui/material_ui.dart';

import '../navigation/app_bottom_navigation_bar.dart';

class MakerHubScaffold extends StatelessWidget {
  const MakerHubScaffold({
    required this.title,
    required this.selectedIndex,
    required this.child,
    this.floatingActionButton,
    super.key,
  });

  final String title;
  final int selectedIndex;
  final Widget child;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth >= 840
                ? 1120.0
                : constraints.maxWidth;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(selectedIndex: selectedIndex),
      floatingActionButton: floatingActionButton,
    );
  }
}
