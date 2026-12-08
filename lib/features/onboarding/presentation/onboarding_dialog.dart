import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

class OnboardingDialog extends StatefulWidget {
  const OnboardingDialog({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends State<OnboardingDialog> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final pages = <({IconData icon, String title, String body})>[
      (
        icon: Icons.precision_manufacturing_outlined,
        title: strings.onboardingTitle,
        body: strings.onboardingWelcome,
      ),
      (
        icon: Icons.cable_outlined,
        title: strings.onboardingConnectionsTitle,
        body: strings.onboardingConnectionsBody,
      ),
      (
        icon: Icons.health_and_safety_outlined,
        title: strings.onboardingSafetyTitle,
        body: strings.onboardingSafetyBody,
      ),
    ];
    final current = pages[_page];

    return AlertDialog(
      key: const Key('onboarding-dialog'),
      icon: Icon(current.icon, size: 40),
      title: Text(current.title, textAlign: TextAlign.center),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current.body, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            Semantics(
              label: 'Page ${_page + 1} of ${pages.length}',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var index = 0; index < pages.length; index++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        index == _page ? Icons.circle : Icons.circle_outlined,
                        size: 12,
                        semanticLabel: null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onComplete,
          child: Text(strings.onboardingSkip),
        ),
        FilledButton(
          onPressed: () {
            if (_page == pages.length - 1) {
              widget.onComplete();
            } else {
              setState(() => _page++);
            }
          },
          child: Text(
            _page == pages.length - 1
                ? strings.onboardingDone
                : strings.onboardingNext,
          ),
        ),
      ],
    );
  }
}
