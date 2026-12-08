import 'package:material_ui/material_ui.dart';

enum StatusChipState { connected, connecting, error }

class StatusChip extends StatelessWidget {
  const StatusChip({required this.state, super.key});

  final StatusChipState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, icon, color) = switch (state) {
      StatusChipState.connected => (
        'Connected',
        Icons.check_circle_outline,
        colorScheme.tertiary,
      ),
      StatusChipState.connecting => (
        'Connecting',
        Icons.sync,
        colorScheme.primary,
      ),
      StatusChipState.error => (
        'Error',
        Icons.error_outline,
        colorScheme.error,
      ),
    };

    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
