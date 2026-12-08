import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../data/wifi_device_discovery.dart';
import '../domain/permission_purpose.dart';
import 'permission_rationale_screen.dart';

class WifiDevicePicker extends ConsumerStatefulWidget {
  const WifiDevicePicker({required this.initialProfile, super.key});

  final ConnectionProfile initialProfile;

  @override
  ConsumerState<WifiDevicePicker> createState() => _WifiDevicePickerState();
}

class _WifiDevicePickerState extends ConsumerState<WifiDevicePicker> {
  late final TextEditingController _hostController;
  late final TextEditingController _portController;
  late final TextEditingController _subnetController;
  List<WifiDiscoveredDevice> _devices = const [];
  List<WifiSubnetScanResult> _scanResults = const [];
  bool _isDiscovering = false;
  bool _isScanningSubnet = false;
  bool _isSaving = false;
  bool _hasScannedSubnet = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final profile = widget.initialProfile;
    _hostController = TextEditingController(
      text: profile.address ?? profile.deviceId ?? '',
    );
    _portController = TextEditingController(
      text: (profile.port ?? _defaultPort(profile.type)).toString(),
    );
    final profileHost = profile.address ?? profile.deviceId ?? '';
    final parsedUri = Uri.tryParse(profileHost);
    _subnetController = TextEditingController(
      text:
          WifiDeviceDiscovery.suggestedPrivateSubnet(
            profileHost.contains('://') ? parsedUri?.host ?? '' : profileHost,
          ) ??
          '',
    );
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _subnetController.dispose();
    super.dispose();
  }

  Future<bool> _requestLocalNetworkAccess() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final granted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const PermissionRationaleScreen(
          purpose: PermissionPurpose.localNetworkConnection,
        ),
      ),
    );
    return granted == true;
  }

  Future<void> _discover() async {
    if (!await _requestLocalNetworkAccess() || !mounted) {
      return;
    }
    setState(() {
      _isDiscovering = true;
      _errorMessage = null;
    });
    try {
      final devices = await const WifiDeviceDiscovery().discover(
        serviceType: _serviceType(widget.initialProfile.type),
      );
      if (mounted) {
        setState(() => _devices = devices);
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Wi-Fi device discovery failed.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _errorMessage = 'Could not discover devices: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isDiscovering = false);
      }
    }
  }

  Future<void> _scanSubnet() async {
    if (!await _requestLocalNetworkAccess() || !mounted) {
      return;
    }
    setState(() {
      _isScanningSubnet = true;
      _hasScannedSubnet = true;
      _scanResults = const [];
      _errorMessage = null;
    });
    try {
      final devices = await const WifiDeviceDiscovery().scanSubnet(
        _subnetController.text,
      );
      if (mounted) {
        setState(() => _scanResults = devices);
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Wi-Fi subnet scan failed.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _errorMessage = 'Could not scan this subnet: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isScanningSubnet = false);
      }
    }
  }

  Future<void> _saveManualHost() async {
    if (!await _requestLocalNetworkAccess() || !mounted) {
      return;
    }
    final endpoint = _hostController.text.trim();
    final port = int.tryParse(_portController.text.trim());
    if (endpoint.isEmpty) {
      setState(() => _errorMessage = 'Enter a hostname or IP address.');
      return;
    }
    if (port == null || port < 1 || port > 65535) {
      setState(() => _errorMessage = 'Port must be between 1 and 65535.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final uri = Uri.tryParse(endpoint);
      final host = endpoint.contains('://') ? uri?.host ?? '' : endpoint;
      if (host.isEmpty) {
        throw const FormatException('The URL does not contain a hostname.');
      }
      final resolved = await WifiDeviceDiscovery.resolveHost(host);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(
        widget.initialProfile.copyWith(
          address: endpoint,
          deviceId: resolved.address,
          port: uri?.hasPort == true ? uri!.port : port,
        ),
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not resolve the manual Wi-Fi host.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _errorMessage = 'Could not reach "$endpoint": $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _selectDevice(WifiDiscoveredDevice device) {
    Navigator.of(context).pop(
      widget.initialProfile.copyWith(
        address: device.address.address,
        deviceId: device.host,
        port: device.port,
      ),
    );
  }

  void _selectScanResult(WifiSubnetScanResult result) {
    final preferredPort = _defaultPort(widget.initialProfile.type);
    Navigator.of(context).pop(
      widget.initialProfile.copyWith(
        address: result.address.address,
        deviceId: result.address.address,
        port: result.openPorts.contains(preferredPort)
            ? preferredPort
            : widget.initialProfile.port ?? preferredPort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Find Wi-Fi device')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Discover ESP devices with mDNS/Bonjour, or enter a hostname or IP '
          'address manually.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _isDiscovering || _isScanningSubnet || _isSaving
              ? null
              : _discover,
          icon: const Icon(Icons.wifi_find),
          label: Text(_isDiscovering ? 'Searching...' : 'Discover on Wi-Fi'),
        ),
        if (_isDiscovering || _isScanningSubnet) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
          const Text('Searching local Wi-Fi. This may take a few seconds.'),
        ],
        if (!_isDiscovering && _devices.isEmpty)
          const ListTile(
            title: Text('No discovered services yet'),
            subtitle: Text(
              'You can still enter an IP address or esp32.local below.',
            ),
          ),
        for (final device in _devices)
          ListTile(
            leading: const Icon(Icons.developer_board),
            title: Text(device.serviceName),
            subtitle: Text(
              '${device.host} · ${device.address.address}:${device.port}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _isSaving ? null : () => _selectDevice(device),
          ),
        const Divider(height: 32),
        Text(
          'Optional subnet scan',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Text(
          'Checks TCP ports 80, 81, 1883, and 3333 on up to 256 hosts in a '
          'private IPv4 subnet. UDP services cannot be detected by this scan.',
        ),
        TextField(
          controller: _subnetController,
          decoration: const InputDecoration(
            labelText: 'Private subnet (CIDR)',
            hintText: '192.168.1.0/24',
          ),
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _isDiscovering || _isScanningSubnet || _isSaving
              ? null
              : _scanSubnet,
          icon: const Icon(Icons.radar),
          label: Text(_isScanningSubnet ? 'Scanning subnet...' : 'Scan subnet'),
        ),
        if (_hasScannedSubnet && !_isScanningSubnet && _scanResults.isEmpty)
          const ListTile(
            title: Text('No open common TCP ports found'),
            subtitle: Text(
              'Check that the phone and ESP are on the same Wi-Fi network.',
            ),
          ),
        for (final result in _scanResults)
          ListTile(
            leading: const Icon(Icons.developer_board),
            title: Text(result.address.address),
            subtitle: Text('Open TCP ports: ${result.openPorts.join(', ')}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _isSaving ? null : () => _selectScanResult(result),
          ),
        const Divider(height: 32),
        Text(
          'Manual host / IP',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        TextField(
          controller: _hostController,
          decoration: const InputDecoration(
            labelText: 'Host, IP address, or URL',
            hintText: 'esp32.local or 192.168.1.50',
          ),
          keyboardType: TextInputType.url,
        ),
        TextField(
          controller: _portController,
          decoration: const InputDecoration(labelText: 'Remote port'),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _isSaving || _isDiscovering || _isScanningSubnet
              ? null
              : _saveManualHost,
          icon: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('Save host to this project'),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            _errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    ),
  );
}

int _defaultPort(ConnectionType type) => switch (type) {
  ConnectionType.wifiTcp => 3333,
  ConnectionType.wifiUdp => 3334,
  ConnectionType.webSocket => 81,
  ConnectionType.http => 80,
  ConnectionType.mqtt => 1883,
  _ => 0,
};

String _serviceType(ConnectionType type) => switch (type) {
  ConnectionType.wifiTcp => '_zeroone._tcp.local',
  ConnectionType.wifiUdp => '_zeroone-udp._udp.local',
  ConnectionType.webSocket => '_zeroone-ws._tcp.local',
  ConnectionType.http => '_http._tcp.local',
  ConnectionType.mqtt => '_zeroone-mqtt._tcp.local',
  _ => '_zeroone._tcp.local',
};
