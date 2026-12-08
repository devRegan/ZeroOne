import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../data/connection_permission_service.dart';
import '../domain/permission_purpose.dart';
import '../providers/connection_providers.dart';

class PermissionGuideScreen extends ConsumerStatefulWidget {
  const PermissionGuideScreen({super.key});

  @override
  ConsumerState<PermissionGuideScreen> createState() =>
      _PermissionGuideScreenState();
}

class _PermissionGuideScreenState extends ConsumerState<PermissionGuideScreen>
    with WidgetsBindingObserver {
  late Future<List<_PurposePermissions>> _permissionsFuture;
  PermissionPurpose? _requesting;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _permissionsFuture = _loadPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermissions();
    }
  }

  Future<List<_PurposePermissions>> _loadPermissions() async {
    final apiLevel = await ref.read(androidApiLevelProvider).getApiLevel();
    final gateway = ref.read(runtimePermissionGatewayProvider);
    final service = ref.read(connectionPermissionServiceProvider);

    return Future.wait(
      PermissionPurpose.values.map((purpose) async {
        final requirements = service.requirementsFor(purpose);
        final statuses = await Future.wait(
          requirements.map((requirement) async {
            if (!isRuntimePermissionRequired(
              purpose,
              requirement.permission,
              apiLevel,
            )) {
              return null;
            }
            return gateway.status(requirement.permission);
          }),
        );
        return _PurposePermissions(
          purpose: purpose,
          requirements: [
            for (var index = 0; index < requirements.length; index++)
              _PermissionStatus(
                requirement: requirements[index],
                status: statuses[index],
              ),
          ],
        );
      }),
    );
  }

  void _refreshPermissions() {
    if (!mounted) {
      return;
    }
    setState(() {
      _permissionsFuture = _loadPermissions();
    });
  }

  Future<void> _requestMissing(PermissionPurpose purpose) async {
    setState(() {
      _requesting = purpose;
      _message = null;
    });
    try {
      final outcome = await ref
          .read(connectionPermissionServiceProvider)
          .request(purpose);
      if (!mounted) {
        return;
      }
      if (!outcome.granted) {
        setState(
          () => _message =
              '${purpose.title} access was not enabled. You can try again '
              'or change it in Android app settings.',
        );
      }
      _refreshPermissions();
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not request ${purpose.title.toLowerCase()} permission.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _message = 'Permission request failed: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _requesting = null);
      }
    }
  }

  Future<void> _openAppSettings() async {
    setState(() => _message = null);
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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permission guide'),
        actions: [
          IconButton(
            tooltip: 'Refresh permission status',
            onPressed: _refreshPermissions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<_PurposePermissions>>(
        future: _permissionsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: ErrorState(
                title: 'Could not load permissions',
                message: snapshot.error.toString(),
                action: TextButton.icon(
                  onPressed: _refreshPermissions,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: LoadingState(message: 'Checking Android permissions...'),
            );
          }
          final permissions = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'See which access is enabled for each feature. Use “Enable '
                'missing” to grant access. To disable or change a permission, '
                'open Android app settings; Android controls those switches.',
                style: theme.textTheme.bodyMedium,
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
              const SizedBox(height: 16),
              for (final item in permissions) ...[
                _PurposePermissionCard(
                  item: item,
                  isRequesting: _requesting == item.purpose,
                  anyRequesting: _requesting != null,
                  onRequest: () => _requestMissing(item.purpose),
                  onOpenSettings: _openAppSettings,
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PurposePermissionCard extends StatelessWidget {
  const _PurposePermissionCard({
    required this.item,
    required this.isRequesting,
    required this.anyRequesting,
    required this.onRequest,
    required this.onOpenSettings,
  });

  final _PurposePermissions item;
  final bool isRequesting;
  final bool anyRequesting;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final required = item.requirements
        .where((permission) => permission.status != null)
        .toList();
    final enabledCount = required
        .where(
          (permission) => permission.status == RuntimePermissionStatus.granted,
        )
        .length;
    final hasMissing = required.length > enabledCount;
    final noRuntimePermissions = item.requirements.isEmpty;

    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: const Icon(Icons.verified_user_outlined),
        title: Text(item.purpose.title),
        subtitle: Text(
          noRuntimePermissions
              ? 'Access is granted per USB device'
              : '$enabledCount of ${required.length} required permissions enabled',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.purpose.explanation),
                const SizedBox(height: 8),
                if (noRuntimePermissions)
                  const _PermissionStatusRow(
                    title: 'USB device access',
                    reason: 'Android asks for access when you select a device.',
                    status: null,
                  )
                else
                  for (final permission in item.requirements)
                    _PermissionStatusRow(
                      title: permission.requirement.label,
                      reason: permission.requirement.reason,
                      status: permission.status,
                    ),
                const SizedBox(height: 8),
                if (!noRuntimePermissions)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        key: Key('enable-permission-${item.purpose.name}'),
                        onPressed: hasMissing && !anyRequesting
                            ? onRequest
                            : null,
                        icon: isRequesting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(
                          isRequesting ? 'Requesting...' : 'Enable missing',
                        ),
                      ),
                      TextButton.icon(
                        onPressed: anyRequesting ? null : onOpenSettings,
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text('Android app settings'),
                      ),
                    ],
                  ),
                if (noRuntimePermissions)
                  Text(
                    'Android manages this permission separately for each USB '
                    'device. There is no app-wide toggle.',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionStatusRow extends StatelessWidget {
  const _PermissionStatusRow({
    required this.title,
    required this.reason,
    required this.status,
  });

  final String title;
  final String reason;
  final RuntimePermissionStatus? status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, icon, color) = switch (status) {
      RuntimePermissionStatus.granted => (
        'Enabled',
        Icons.check_circle_outline,
        theme.colorScheme.primary,
      ),
      RuntimePermissionStatus.denied => (
        'Off',
        Icons.cancel_outlined,
        theme.colorScheme.error,
      ),
      RuntimePermissionStatus.permanentlyDenied => (
        'Blocked',
        Icons.block_outlined,
        theme.colorScheme.error,
      ),
      RuntimePermissionStatus.restricted => (
        'Restricted',
        Icons.lock_outline,
        theme.colorScheme.error,
      ),
      null => (
        'Not required',
        Icons.remove_circle_outline,
        theme.colorScheme.onSurfaceVariant,
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(reason, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Icon(icon, size: 18, color: color),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PurposePermissions {
  const _PurposePermissions({
    required this.purpose,
    required this.requirements,
  });

  final PermissionPurpose purpose;
  final List<_PermissionStatus> requirements;
}

class _PermissionStatus {
  const _PermissionStatus({required this.requirement, required this.status});

  final PermissionRequirement requirement;
  final RuntimePermissionStatus? status;
}
