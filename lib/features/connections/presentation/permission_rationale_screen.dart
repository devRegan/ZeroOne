import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/permission_purpose.dart';
import '../providers/connection_providers.dart';

class PermissionRationaleScreen extends ConsumerStatefulWidget {
  const PermissionRationaleScreen({required this.purpose, super.key});

  final PermissionPurpose purpose;

  @override
  ConsumerState<PermissionRationaleScreen> createState() =>
      _PermissionRationaleScreenState();
}

class _PermissionRationaleScreenState
    extends ConsumerState<PermissionRationaleScreen> {
  bool _isRequesting = false;
  bool _permanentlyDenied = false;
  String? _message;

  Future<void> _requestPermission() async {
    final service = ref.read(connectionPermissionServiceProvider);
    final requirements = service.requirementsFor(widget.purpose);
    if (requirements.isEmpty) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isRequesting = true;
      _message = null;
      _permanentlyDenied = false;
    });
    try {
      final outcome = await service.request(widget.purpose);
      if (!mounted) {
        return;
      }
      if (outcome.granted) {
        Navigator.of(context).pop(true);
        return;
      }
      final requirement = requirements.firstWhere(
        (item) => item.permission == outcome.deniedPermission,
      );
      setState(() {
        _permanentlyDenied = outcome.permanentlyDenied;
        _message = outcome.permanentlyDenied
            ? '${requirement.label} was blocked. Open app settings to allow it.'
            : '${requirement.label} was not granted. You can try again when '
                  'you are ready to use this feature.';
      });
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not request ${widget.purpose.title.toLowerCase()} permission.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _message = 'Permission request failed: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isRequesting = false);
      }
    }
  }

  Future<void> _openSettings() async {
    try {
      final opened = await openAppSettings();
      if (!opened && mounted) {
        setState(() => _message = 'Could not open Android app settings.');
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not open Android app settings.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _message = 'Could not open app settings: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final requirements = ref
        .watch(connectionPermissionServiceProvider)
        .requirementsFor(widget.purpose);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.purpose.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(widget.purpose.explanation, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Access requested', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                if (requirements.isEmpty)
                  Text(widget.purpose.explanation)
                else
                  for (final requirement in requirements) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.shield_outlined),
                      title: Text(requirement.label),
                      subtitle: Text(requirement.reason),
                    ),
                  ],
                if (widget.purpose == PermissionPurpose.bluetoothConnection)
                  const Text(
                    'Android 11 and earlier may use location permission for '
                    'Bluetooth scans. ZeroOne does not use it to derive '
                    'your physical location.',
                  ),
                if (widget.purpose == PermissionPurpose.wifiDiscovery)
                  const Text(
                    'Location is requested only on Android 12 and earlier, '
                    'where the operating system requires it for Wi-Fi scans.',
                  ),
                if (widget.purpose == PermissionPurpose.localNetworkConnection)
                  const Text(
                    'Android 17 (API 37) asks for local network access. '
                    'Earlier Android versions use the normal network permission.',
                  ),
                if (widget.purpose == PermissionPurpose.backgroundNotifications)
                  const Text(
                    'Android 12 and earlier do not show a runtime notification '
                    'permission prompt.',
                  ),
              ],
            ),
          ),
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(
              _message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (_permanentlyDenied)
            OutlinedButton.icon(
              onPressed: _isRequesting ? null : _openSettings,
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Open app settings'),
            )
          else
            PrimaryButton(
              label: _isRequesting
                  ? 'Requesting...'
                  : requirements.isEmpty
                  ? 'Done'
                  : 'Continue',
              onPressed: _isRequesting ? null : _requestPermission,
            ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isRequesting
                ? null
                : () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
        ],
      ),
    );
  }
}
