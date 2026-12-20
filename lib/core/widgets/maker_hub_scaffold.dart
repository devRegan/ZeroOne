import 'package:material_ui/material_ui.dart';

import '../navigation/app_bottom_navigation_bar.dart';

const _wideNavigationBreakpoint = 840.0;
const _wideContentMaxWidth = 1120.0;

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
      appBar: AppBar(title: Text(title), scrolledUnderElevation: 0),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final useRail = constraints.maxWidth >= _wideNavigationBreakpoint;
          final content = SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: useRail
                      ? _wideContentMaxWidth
                      : constraints.maxWidth,
                ),
                child: child,
              ),
            ),
          );

          if (!useRail) return content;

          return Row(
            children: [
              AppNavigationRail(selectedIndex: selectedIndex),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(child: content),
            ],
          );
        },
      ),
      bottomNavigationBar:
          MediaQuery.sizeOf(context).width < _wideNavigationBreakpoint
          ? AppBottomNavigationBar(selectedIndex: selectedIndex)
          : null,
      floatingActionButton: floatingActionButton,
    );
  }
}
