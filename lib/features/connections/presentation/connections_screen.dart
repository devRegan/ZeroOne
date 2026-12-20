import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../../core/widgets/section_header.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/domain/models/project.dart';
import '../../projects/domain/models/usb_serial_settings.dart';
import '../../projects/providers/project_providers.dart';
import '../domain/connection_status.dart';
import '../domain/device_connection.dart' as device_connection;
import '../domain/permission_purpose.dart';
import '../providers/connection_providers.dart';
import 'bluetooth_device_picker.dart';
import 'connection_profile_editor.dart';
import 'permission_rationale_screen.dart';
import 'usb_serial_device_picker.dart';
import 'wifi_device_picker.dart';
import 'wifi_provisioning_screen.dart';

class ConnectionsScreen extends ConsumerWidget {
  const ConnectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final connectionStatuses = ref.watch(connectionManagerProvider);

    return MakerHubScaffold(
      title: 'Connections',
      selectedIndex: 1,
      child: projects.when(
        data: (items) => _buildContent(context, ref, items, connectionStatuses),
        loading: () => const Center(
          child: LoadingState(message: 'Loading saved connection profiles...'),
        ),
        error: (error, stackTrace) => Center(
          child: ErrorState(
            title: 'Could not load connections',
            message: error.toString(),
            action: TextButton(
              onPressed: () => ref.invalidate(projectsProvider),
              child: const Text('Try again'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<Project> projects,
    Map<String, ProjectConnectionStatus> connectionStatuses,
  ) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SectionHeader(
          title: 'Project profiles',
          subtitle: "Manage each project's saved hardware profile.",
        ),
        const SizedBox(height: 8),
        Text(
          'Connect to maker boards over Bluetooth, Wi-Fi, or USB serial, '
          'or use Mock to test without hardware.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (projects.isEmpty)
          const EmptyState(
            title: 'No projects yet',
            message: 'Create a project before adding a connection profile.',
            icon: Icons.cable_outlined,
          )
        else
          for (final project in projects) ...[
            _ProjectConnectionCard(
              project: project,
              status:
                  connectionStatuses[project.id] ??
                  const ProjectConnectionStatus(),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => const WifiProvisioningScreen(),
            ),
          ),
          icon: const Icon(Icons.wifi_password),
          label: const Text('Provision ESP Wi-Fi'),
        ),
      ],
    );
  }
}

class _ProjectConnectionCard extends ConsumerWidget {
  const _ProjectConnectionCard({required this.project, required this.status});

  final Project project;
  final ProjectConnectionStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = project.connectionProfile;
    final isMock = profile?.type == ConnectionType.mock;
    final isBluetooth =
        profile?.type == ConnectionType.ble ||
        profile?.type == ConnectionType.bluetoothClassic;
    final isWifi = switch (profile?.type) {
      ConnectionType.wifiTcp ||
      ConnectionType.wifiUdp ||
      ConnectionType.webSocket ||
      ConnectionType.http ||
      ConnectionType.mqtt => true,
      _ => false,
    };
    final isUsbSerial = profile?.type == ConnectionType.usbSerial;
    final isNetwork = isBluetooth || isWifi;
    final isSupported =
        isMock ||
        (isBluetooth &&
            (profile?.type != ConnectionType.bluetoothClassic ||
                defaultTargetPlatform == TargetPlatform.android)) ||
        isWifi ||
        (isUsbSerial && defaultTargetPlatform == TargetPlatform.android);
    final profileReady = switch (profile?.type) {
      ConnectionType.mock => true,
      ConnectionType.bluetoothClassic => profile?.deviceId?.isNotEmpty ?? false,
      ConnectionType.ble =>
        (profile?.deviceId?.isNotEmpty ?? false) &&
            (profile?.serviceUuid?.isNotEmpty ?? false) &&
            (profile?.writeCharacteristicUuid?.isNotEmpty ?? false) &&
            (profile?.notifyCharacteristicUuid?.isNotEmpty ?? false),
      ConnectionType.wifiTcp ||
      ConnectionType.wifiUdp ||
      ConnectionType.webSocket ||
      ConnectionType.http =>
        (profile?.address?.isNotEmpty ?? false) ||
            (profile?.deviceId?.isNotEmpty ?? false),
      ConnectionType.mqtt =>
        ((profile?.address?.isNotEmpty ?? false) ||
                (profile?.deviceId?.isNotEmpty ?? false)) &&
            ((profile?.mqttPublishTopic?.isNotEmpty ?? false) ||
                (profile?.mqttSubscribeTopic?.isNotEmpty ?? false)),
      ConnectionType.usbSerial =>
        profile?.usbVendorId != null && profile?.usbProductId != null,
      _ => false,
    };
    final isActive = switch (status.state) {
      device_connection.ConnectionState.connected ||
      device_connection.ConnectionState.connecting ||
      device_connection.ConnectionState.reconnecting ||
      device_connection.ConnectionState.disconnecting => true,
      _ => false,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile == null
                          ? 'No saved connection profile'
                          : _profileDescription(profile),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: profile == null ? 'Add profile' : 'Edit profile',
                onPressed: () => _editProfile(context, ref, project),
                icon: Icon(
                  profile == null ? Icons.add_link : Icons.edit_outlined,
                ),
              ),
            ],
          ),
          if (profile != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _ConnectionStateBadge(
                  state: status.state,
                  unsupported: !isSupported,
                ),
                Text(
                  profile.autoReconnect
                      ? 'Auto-reconnect on'
                      : 'Auto-reconnect off',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                if (status.state ==
                    device_connection.ConnectionState.reconnecting)
                  Text(
                    'Attempt ${status.reconnectAttempt}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
              ],
            ),
            if (!isSupported) ...[
              const SizedBox(height: 8),
              Text(
                'This transport is not available yet.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (status.lastMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                'Latest data: ${status.lastMessage}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isBluetooth)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _selectBluetoothDevice(context, ref, project, profile),
                    icon: const Icon(Icons.bluetooth_searching),
                    label: Text(
                      profileReady ? 'Change device' : 'Select device',
                    ),
                  ),
                if (isWifi)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _selectWifiDevice(context, ref, project, profile),
                    icon: const Icon(Icons.wifi_find),
                    label: const Text('Discover / enter host'),
                  ),
                if (isUsbSerial)
                  OutlinedButton.icon(
                    onPressed: defaultTargetPlatform == TargetPlatform.android
                        ? () => _selectUsbSerialDevice(
                            context,
                            ref,
                            project,
                            profile,
                          )
                        : null,
                    icon: const Icon(Icons.usb),
                    label: Text(
                      profileReady ? 'Change USB device' : 'Select USB device',
                    ),
                  ),
                FilledButton.icon(
                  onPressed: !isSupported || !profileReady
                      ? null
                      : () =>
                            _toggleConnection(context, ref, project, isActive),
                  icon: Icon(isActive ? Icons.link_off : Icons.link),
                  label: Text(isActive ? 'Disconnect' : 'Connect'),
                ),
                if (isMock &&
                    status.state == device_connection.ConnectionState.connected)
                  OutlinedButton.icon(
                    onPressed: () => _sendPing(context, ref, project.id),
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Send test message'),
                  ),
                if (isMock &&
                    profile.autoReconnect &&
                    status.state == device_connection.ConnectionState.connected)
                  OutlinedButton.icon(
                    onPressed: () => _simulateDrop(context, ref, project.id),
                    icon: const Icon(Icons.wifi_off_outlined),
                    label: const Text('Simulate drop'),
                  ),
              ],
            ),
            if (isBluetooth && !profileReady) ...[
              const SizedBox(height: 8),
              Text(
                profile.type == ConnectionType.ble
                    ? 'Select a BLE device and configure its GATT service and characteristics.'
                    : 'Select a device already paired in Android Bluetooth settings.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (isUsbSerial && !profileReady) ...[
              const SizedBox(height: 8),
              Text(
                'Select a USB serial device before connecting.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (!isMock &&
                (isNetwork || isUsbSerial) &&
                status.state ==
                    device_connection.ConnectionState.connected) ...[
              const SizedBox(height: 12),
              _TextMessageSender(projectId: project.id),
            ],
            if (isUsbSerial &&
                status.state == device_connection.ConnectionState.connected)
              _UsbSerialLineControls(
                projectId: project.id,
                initialDtr: profile.usbDtr,
                initialRts: profile.usbRts,
              ),
          ] else ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _editProfile(context, ref, project),
              icon: const Icon(Icons.add),
              label: const Text('Add connection profile'),
            ),
          ],
        ],
      ),
    );
  }

  String _profileDescription(ConnectionProfile profile) {
    final endpoint = profile.address ?? profile.deviceId;
    final details = <String>[profile.type.label];
    if (endpoint != null && endpoint.isNotEmpty) {
      details.add(endpoint);
    }
    if (profile.port != null) {
      details.add('port ${profile.port}');
    }
    if (profile.baudRate != null && profile.type != ConnectionType.usbSerial) {
      details.add('${profile.baudRate} baud');
    }
    if (profile.type == ConnectionType.usbSerial) {
      final vendorId = profile.usbVendorId;
      final productId = profile.usbProductId;
      if (vendorId != null && productId != null) {
        details.add(
          'USB ${vendorId.toRadixString(16).padLeft(4, '0')}:'
          '${productId.toRadixString(16).padLeft(4, '0')}',
        );
      }
      details.add(
        '${profile.baudRate ?? 9600} baud · ${profile.usbDataBits}'
        '${profile.usbParity.name.toUpperCase()[0]}'
        '${switch (profile.usbStopBits) {
          UsbSerialStopBits.one => '1',
          UsbSerialStopBits.onePointFive => '1.5',
          UsbSerialStopBits.two => '2',
        }}',
      );
      if (profile.autoConnectOnAttach) {
        details.add('auto-connect on attach');
      }
    }
    return details.join(' · ');
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) async {
    final profile = await showDialog<ConnectionProfile>(
      context: context,
      builder: (_) =>
          ConnectionProfileEditor(initialProfile: project.connectionProfile),
    );
    if (profile == null || !context.mounted) {
      return;
    }
    await _saveProfile(context, ref, project, profile);
  }

  Future<void> _selectBluetoothDevice(
    BuildContext context,
    WidgetRef ref,
    Project project,
    ConnectionProfile profile,
  ) async {
    final selected = await Navigator.of(context).push<ConnectionProfile>(
      MaterialPageRoute<ConnectionProfile>(
        builder: (_) =>
            BluetoothDevicePicker(type: profile.type, initialProfile: profile),
      ),
    );
    if (selected == null || !context.mounted) {
      return;
    }

    await _saveProfile(context, ref, project, selected);
  }

  Future<void> _selectWifiDevice(
    BuildContext context,
    WidgetRef ref,
    Project project,
    ConnectionProfile profile,
  ) async {
    final selected = await Navigator.of(context).push<ConnectionProfile>(
      MaterialPageRoute<ConnectionProfile>(
        builder: (_) => WifiDevicePicker(initialProfile: profile),
      ),
    );
    if (selected == null || !context.mounted) {
      return;
    }
    await _saveProfile(context, ref, project, selected);
  }

  Future<void> _selectUsbSerialDevice(
    BuildContext context,
    WidgetRef ref,
    Project project,
    ConnectionProfile profile,
  ) async {
    final selected = await Navigator.of(context).push<ConnectionProfile>(
      MaterialPageRoute<ConnectionProfile>(
        builder: (_) => UsbSerialDevicePicker(initialProfile: profile),
      ),
    );
    if (selected == null || !context.mounted) {
      return;
    }
    await _saveProfile(context, ref, project, selected);
  }

  Future<void> _saveProfile(
    BuildContext context,
    WidgetRef ref,
    Project project,
    ConnectionProfile profile,
  ) async {
    try {
      final manager = ref.read(connectionManagerProvider.notifier);
      final currentStatus = ref.read(connectionManagerProvider)[project.id];
      final connectionIsActive =
          currentStatus?.state == device_connection.ConnectionState.connected ||
          currentStatus?.state ==
              device_connection.ConnectionState.connecting ||
          currentStatus?.state ==
              device_connection.ConnectionState.disconnecting ||
          currentStatus?.state ==
              device_connection.ConnectionState.reconnecting;
      if (connectionIsActive && project.connectionProfile != profile) {
        await manager.disconnect(project.id);
      }
      await ref
          .read(projectRepositoryProvider)
          .update(
            project.copyWith(
              connectionProfile: profile,
              updatedAt: DateTime.now(),
            ),
          );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save the connection profile for "${project.name}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        _showMessage(context, 'Could not save profile: $error');
      }
    }
  }

  Future<void> _toggleConnection(
    BuildContext context,
    WidgetRef ref,
    Project project,
    bool isActive,
  ) async {
    try {
      final manager = ref.read(connectionManagerProvider.notifier);
      if (isActive) {
        await manager.disconnect(project.id);
      } else {
        final profile = project.connectionProfile;
        if (profile == null) {
          return;
        }
        if (defaultTargetPlatform == TargetPlatform.android &&
            (profile.type == ConnectionType.ble ||
                profile.type == ConnectionType.bluetoothClassic ||
                profile.type == ConnectionType.wifiTcp ||
                profile.type == ConnectionType.wifiUdp ||
                profile.type == ConnectionType.webSocket ||
                profile.type == ConnectionType.http ||
                profile.type == ConnectionType.mqtt ||
                profile.type == ConnectionType.usbSerial)) {
          final granted = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (_) => PermissionRationaleScreen(
                purpose: switch (profile.type) {
                  ConnectionType.ble => PermissionPurpose.bluetoothConnection,
                  ConnectionType.bluetoothClassic =>
                    PermissionPurpose.bluetoothClassicConnection,
                  ConnectionType.usbSerial => PermissionPurpose.usbDevice,
                  _ => PermissionPurpose.localNetworkConnection,
                },
              ),
            ),
          );
          if (granted != true || !context.mounted) {
            return;
          }
        }
        await manager.connect(
          project.id,
          profile,
          protocolSettings: project.protocolSettings,
        );
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Connection action failed for "${project.name}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        _showMessage(context, 'Connection action failed: $error');
      }
    }
  }

  Future<void> _sendPing(
    BuildContext context,
    WidgetRef ref,
    String projectId,
  ) async {
    try {
      await ref
          .read(connectionManagerProvider.notifier)
          .send(projectId, Uint8List.fromList(utf8.encode('ping')));
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not send a mock test message.',
        error: error,
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        _showMessage(context, 'Could not send test message: $error');
      }
    }
  }

  void _simulateDrop(BuildContext context, WidgetRef ref, String projectId) {
    try {
      ref.read(connectionManagerProvider.notifier).simulateDrop(projectId);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not simulate connection drop.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage(context, 'Could not simulate disconnect: $error');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TextMessageSender extends ConsumerStatefulWidget {
  const _TextMessageSender({required this.projectId});

  final String projectId;

  @override
  ConsumerState<_TextMessageSender> createState() => _TextMessageSenderState();
}

class _TextMessageSenderState extends ConsumerState<_TextMessageSender> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _controller.text;
    if (message.isEmpty) {
      return;
    }
    setState(() => _sending = true);
    try {
      final line = message.endsWith('\n') ? message : '$message\n';
      await ref
          .read(connectionManagerProvider.notifier)
          .send(widget.projectId, Uint8List.fromList(utf8.encode(line)));
      _controller.clear();
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not send connection text.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not send text: $error')));
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: _controller,
          decoration: const InputDecoration(
            labelText: 'Send text',
            hintText: 'Message sent as a newline-terminated line',
          ),
          onSubmitted: (_) => _send(),
        ),
      ),
      const SizedBox(width: 8),
      IconButton.filled(
        tooltip: 'Send text',
        onPressed: _sending ? null : _send,
        icon: _sending
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.send),
      ),
    ],
  );
}

class _UsbSerialLineControls extends ConsumerStatefulWidget {
  const _UsbSerialLineControls({
    required this.projectId,
    required this.initialDtr,
    required this.initialRts,
  });

  final String projectId;
  final bool initialDtr;
  final bool initialRts;

  @override
  ConsumerState<_UsbSerialLineControls> createState() =>
      _UsbSerialLineControlsState();
}

class _UsbSerialLineControlsState
    extends ConsumerState<_UsbSerialLineControls> {
  late bool _dtr = widget.initialDtr;
  late bool _rts = widget.initialRts;
  bool _updating = false;

  @override
  void didUpdateWidget(covariant _UsbSerialLineControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialDtr != widget.initialDtr) {
      _dtr = widget.initialDtr;
    }
    if (oldWidget.initialRts != widget.initialRts) {
      _rts = widget.initialRts;
    }
  }

  Future<void> _setLine({required bool dtr, required bool value}) async {
    final previous = dtr ? _dtr : _rts;
    setState(() {
      if (dtr) {
        _dtr = value;
      } else {
        _rts = value;
      }
      _updating = true;
    });
    try {
      final manager = ref.read(connectionManagerProvider.notifier);
      if (dtr) {
        await manager.setUsbSerialDtr(widget.projectId, value);
      } else {
        await manager.setUsbSerialRts(widget.projectId, value);
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not change USB serial ${dtr ? 'DTR' : 'RTS'}.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() {
          if (dtr) {
            _dtr = previous;
          } else {
            _rts = previous;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change serial line: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _updating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('DTR'),
        subtitle: const Text('Toggle to reset boards wired for auto-reset.'),
        value: _dtr,
        onChanged: _updating
            ? null
            : (value) => _setLine(dtr: true, value: value),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('RTS'),
        value: _rts,
        onChanged: _updating
            ? null
            : (value) => _setLine(dtr: false, value: value),
      ),
    ],
  );
}

class _ConnectionStateBadge extends StatelessWidget {
  const _ConnectionStateBadge({required this.state, this.unsupported = false});

  final device_connection.ConnectionState state;
  final bool unsupported;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (label, icon, color) = unsupported
        ? ('Coming soon', Icons.hourglass_empty, colors.outline)
        : switch (state) {
            device_connection.ConnectionState.connected => (
              'Connected',
              Icons.check_circle_outline,
              colors.tertiary,
            ),
            device_connection.ConnectionState.connecting => (
              'Connecting',
              Icons.sync,
              colors.primary,
            ),
            device_connection.ConnectionState.disconnecting => (
              'Disconnecting',
              Icons.sync_disabled,
              colors.primary,
            ),
            device_connection.ConnectionState.reconnecting => (
              'Reconnecting',
              Icons.sync,
              colors.primary,
            ),
            device_connection.ConnectionState.error => (
              'Error',
              Icons.error_outline,
              colors.error,
            ),
            device_connection.ConnectionState.disconnected => (
              'Disconnected',
              Icons.link_off,
              colors.outline,
            ),
          };

    return DecoratedBox(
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
    );
  }
}
