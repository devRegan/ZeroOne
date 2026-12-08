import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/onboarding_provider.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/presentation/permission_guide_screen.dart';
import 'onboarding_dialog.dart';

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    return MakerHubScaffold(
      title: strings.helpTitle,
      selectedIndex: 4,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SectionHeader(title: strings.helpTitle, subtitle: strings.helpIntro),
          const SizedBox(height: 16),
          _HelpCard(
            icon: Icons.folder_open_outlined,
            title: strings.helpProjectsTitle,
            body: strings.helpProjectsBody,
          ),
          _HelpCard(
            icon: Icons.cable_outlined,
            title: strings.helpConnectionsTitle,
            body: strings.helpConnectionsBody,
          ),
          _HelpCard(
            icon: Icons.health_and_safety_outlined,
            title: strings.helpSafetyTitle,
            body: strings.helpSafetyBody,
          ),
          _HelpCard(
            icon: Icons.lock_outline,
            title: strings.helpDataTitle,
            body: strings.helpDataBody,
          ),
          _HelpCard(
            icon: Icons.build_outlined,
            title: strings.helpTroubleshootingTitle,
            body: strings.helpTroubleshootingBody,
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(strings.helpPermissionGuide),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const PermissionGuideScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.waving_hand_outlined),
                  title: Text(strings.helpReplayOnboarding),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showOnboarding(context, ref),
                ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Open Settings'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.settings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOnboarding(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => OnboardingDialog(
        onComplete: () {
          unawaited(_completeOnboarding(dialogContext, context, ref));
        },
      ),
    );
  }

  Future<void> _completeOnboarding(
    BuildContext dialogContext,
    BuildContext screenContext,
    WidgetRef ref,
  ) async {
    try {
      await ref.read(onboardingProvider.notifier).complete();
      if (dialogContext.mounted) {
        Navigator.of(dialogContext).pop();
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save onboarding completion.',
        error: error,
        stackTrace: stackTrace,
      );
      if (screenContext.mounted) {
        ScaffoldMessenger.of(screenContext).showSnackBar(
          const SnackBar(content: Text('Could not save the welcome guide.')),
        );
      }
    }
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon),
          title: Text(title),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(body),
          ),
        ),
      ),
    );
  }
}
