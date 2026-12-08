import 'package:material_ui/material_ui.dart';

import 'app_card.dart';
import 'empty_state.dart';
import 'maker_hub_scaffold.dart';

class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    required this.title,
    required this.description,
    required this.icon,
    required this.selectedIndex,
    this.footer,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final int selectedIndex;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return MakerHubScaffold(
      title: title,
      selectedIndex: selectedIndex,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: AppCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EmptyState(title: title, message: description, icon: icon),
                  if (footer != null) ...[const Divider(height: 24), footer!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
