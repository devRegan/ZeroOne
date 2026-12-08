import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart' as ble;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/domain/models/project.dart';
import '../../projects/providers/project_providers.dart';
import '../data/ble_device_discovery.dart';
import '../data/bluetooth_device_connection_factory.dart';
import '../data/classic_bluetooth_service.dart';
import '../domain/ble_connection_preset.dart';
import '../domain/permission_purpose.dart';
import '../providers/connection_providers.dart';
import 'permission_rationale_screen.dart';

class BluetoothDevicePicker extends ConsumerStatefulWidget {
  const BluetoothDevicePicker({
    required this.type,
    required this.initialProfile,
    super.key,
  });

  final ConnectionType type;
  final ConnectionProfile? initialProfile;

  @override
  ConsumerState<BluetoothDevicePicker> createState() =>
      _BluetoothDevicePickerState();
}

class _BluetoothDevicePickerState
    extends ConsumerState<BluetoothDevicePicker> {
  final _serviceFilter = TextEditingController();
  final _nameFilter = TextEditingController();
  StreamSubscription<ble.DiscoveredDevice>? _scanSubscription;
  Timer? _scanTimer;
  final Map<String, ble.DiscoveredDevice> _scanResults = {};
  List<PairedBluetoothDevice> _pairedDevices = const [];
  List<BleServiceInfo> _discoveredServices = const [];
  ble.DiscoveredDevice? _selectedDevice;
  String? _selectedServiceUuid;
  String? _selectedWriteUuid;
  String? _selectedNotifyUuid;
  bool _isScanning = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _scanTimer?.cancel();
    unawaited(_scanSubscription?.cancel());
    _serviceFilter.dispose();
    _nameFilter.dispose();
    super.dispose();
  }

  Future<bool> _requestBluetoothAccess() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final purpose = widget.type == ConnectionType.ble
        ? PermissionPurpose.bluetoothConnection
        : PermissionPurpose.bluetoothClassicConnection;
    final granted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PermissionRationaleScreen(purpose: purpose),
      ),
    );
    return granted == true;
  }

  Future<void> _scanBle() async {
    if (!await _requestBluetoothAccess() || !mounted) {
      return;
    }
    final serviceFilter = _serviceFilter.text.trim();
    if (serviceFilter.isNotEmpty) {
      try {
        ble.Uuid.parse(serviceFilter);
      } on FormatException {
        setState(() => _errorMessage = 'Enter a valid service UUID filter.');
        return;
      }
    }
    await _stopScan();
    setState(() {
      _scanResults.clear();
      _isScanning = true;
      _errorMessage = null;
    });
    final discovery = BleDeviceDiscovery(ref.read(reactiveBleClientProvider));
    _scanSubscription = discovery
        .scan(advertisedServiceUuid: serviceFilter)
        .listen(
          (device) {
            if (!mounted) {
              return;
            }
            setState(() => _scanResults[device.id] = device);
          },
          onError: (Object error, StackTrace stackTrace) {
            appLogger.e(
              'Bluetooth LE scan failed.',
              error: error,
              stackTrace: stackTrace,
            );
            if (mounted) {
              setState(() {
                _isScanning = false;
                _errorMessage = 'Could not scan for BLE devices: $error';
              });
            }
          },
        );
    _scanTimer = Timer(const Duration(seconds: 15), () {
      unawaited(_stopScan());
    });
  }

  Future<void> _stopScan() async {
    _scanTimer?.cancel();
    _scanTimer = null;
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    if (mounted && _isScanning) {
      setState(() => _isScanning = false);
    }
  }

  Future<void> _loadClassicDevices() async {
    if (!await _requestBluetoothAccess() || !mounted) {
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final devices = await ref
          .read(classicBluetoothServiceProvider)
          .pairedDevices();
      if (mounted) {
        setState(() => _pairedDevices = devices);
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not list paired Bluetooth devices.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _errorMessage = 'Could not load paired devices: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectBleDevice(ble.DiscoveredDevice device) async {
    await _stopScan();
    setState(() {
      _isLoading = true;
      _selectedDevice = device;
      _discoveredServices = const [];
      _selectedServiceUuid = null;
      _selectedWriteUuid = null;
      _selectedNotifyUuid = null;
      _errorMessage = null;
    });
    try {
      final services = await BleDeviceDiscovery(
        ref.read(reactiveBleClientProvider),
      ).discoverServices(device.id);
      if (!mounted) {
        return;
      }
      setState(() => _discoveredServices = services);
      if (services.isNotEmpty) {
        _selectService(services.first.uuid);
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not discover services on "${device.name}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _errorMessage = 'Could not discover BLE services: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _selectService(String serviceUuid) {
    final service = _discoveredServices.where(
      (item) => item.uuid == serviceUuid,
    );
    if (service.isEmpty) {
      return;
    }
    final characteristics = service.first.characteristics;
    final write = characteristics.where(
      (item) => item.isWritableWithResponse || item.isWritableWithoutResponse,
    );
    final notify = characteristics.where(
      (item) => item.isNotifiable || item.isIndicatable,
    );
    setState(() {
      _selectedServiceUuid = serviceUuid;
      _selectedWriteUuid = write.isEmpty
          ? null
          : write.first.uuid;
      _selectedNotifyUuid = notify.isEmpty
          ? null
          : notify.first.uuid;
    });
  }

  void _applyPreset(BleConnectionPreset preset) {
    final serviceUuid = _normalizeUuid(preset.serviceUuid);
    final service = _discoveredServices.where(
      (item) => item.uuid == serviceUuid,
    );
    if (service.isEmpty) {
      setState(
        () => _errorMessage =
            '${preset.name} service was not found on this device.',
      );
      return;
    }
    final available = service.first.characteristics
        .map((item) => item.uuid)
        .toSet();
    final writeUuid = _normalizeUuid(preset.writeCharacteristicUuid);
    final notifyUuid = _normalizeUuid(preset.notifyCharacteristicUuid);
    if (!available.contains(writeUuid) || !available.contains(notifyUuid)) {
      setState(
        () => _errorMessage =
            '${preset.name} write/notify characteristics were not found.',
      );
      return;
    }
    setState(() {
      _errorMessage = null;
      _selectedServiceUuid = serviceUuid;
      _selectedWriteUuid = writeUuid;
      _selectedNotifyUuid = notifyUuid;
    });
  }

  void _selectClassicDevice(PairedBluetoothDevice device) {
    Navigator.of(context).pop(
      (widget.initialProfile ??
              const ConnectionProfile(type: ConnectionType.bluetoothClassic))
          .copyWith(
            type: ConnectionType.bluetoothClassic,
            address: device.name,
            deviceId: device.address,
            serviceUuid:
                widget.initialProfile?.serviceUuid ??
                ClassicDeviceConnection.defaultSppUuid,
          ),
    );
  }

  void _saveBleProfile() {
    final device = _selectedDevice;
    if (device == null ||
        _selectedServiceUuid == null ||
        _selectedWriteUuid == null ||
        _selectedNotifyUuid == null) {
      setState(
        () => _errorMessage =
            'Choose a BLE device, service, write characteristic, and notify characteristic.',
      );
      return;
    }
    Navigator.of(context).pop(
      (widget.initialProfile ?? const ConnectionProfile(type: ConnectionType.ble))
          .copyWith(
            type: ConnectionType.ble,
            address: device.name.isEmpty ? device.id : device.name,
            deviceId: device.id,
            serviceUuid: _selectedServiceUuid,
            writeCharacteristicUuid: _selectedWriteUuid,
            notifyCharacteristicUuid: _selectedNotifyUuid,
          ),
    );
  }

  String _normalizeUuid(String value) =>
      ble.Uuid.parse(value).expanded.toString().toLowerCase();

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider);
    final isBle = widget.type == ConnectionType.ble;
    final classicAvailable = defaultTargetPlatform == TargetPlatform.android;
    final nameFilter = _nameFilter.text.trim().toLowerCase();
    final visibleResults = _scanResults.values
        .where(
          (device) =>
              nameFilter.isEmpty ||
              device.name.toLowerCase().contains(nameFilter),
        )
        .toList()
      ..sort((left, right) => right.rssi.compareTo(left.rssi));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isBle ? 'Bluetooth LE devices' : 'Paired Bluetooth devices',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            isBle
                ? 'Scan for a BLE board. Select its GATT service and the '
                      'characteristics used for writing and notifications.'
                : 'Pair the HC-05, HC-06, or ESP32 in Android Bluetooth settings, '
                      'then refresh this list.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          if (isBle) ...[
            TextField(
              controller: _serviceFilter,
              decoration: const InputDecoration(
                labelText: 'Advertised service UUID filter (optional)',
                hintText: 'e.g. 6E400001-B5A3-F393-E0A9-E50E24DCCA9E',
              ),
            ),
            TextField(
              controller: _nameFilter,
              decoration: const InputDecoration(
                labelText: 'Name filter',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _isScanning ? _stopScan : _scanBle,
              icon: Icon(_isScanning ? Icons.stop : Icons.bluetooth_searching),
              label: Text(_isScanning ? 'Stop scan' : 'Scan for BLE devices'),
            ),
            if (_isScanning)
              const ListTile(
                leading: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                title: Text('Scanning…'),
                subtitle: Text('Scan stops automatically after 15 seconds.'),
              ),
            if (visibleResults.isEmpty && !_isScanning)
              const ListTile(
                title: Text('No scan results yet'),
                subtitle: Text('Start a scan to find nearby BLE devices.'),
              ),
            for (final device in visibleResults)
              ListTile(
                leading: const Icon(Icons.bluetooth),
                title: Text(device.name.isEmpty ? 'Unnamed device' : device.name),
                subtitle: Text('${device.id}\nRSSI ${device.rssi} dBm'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: _isLoading ? null : () => _selectBleDevice(device),
              ),
            if (_selectedDevice != null) ...[
              const Divider(height: 32),
              Text(
                'GATT settings · ${_selectedDevice!.name.isEmpty ? _selectedDevice!.id : _selectedDevice!.name}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_isLoading)
                const LinearProgressIndicator()
              else if (_discoveredServices.isEmpty)
                const Text('No GATT services were discovered.'),
              if (_discoveredServices.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: _selectedServiceUuid,
                  decoration: const InputDecoration(labelText: 'GATT service'),
                  items: [
                    for (final service in _discoveredServices)
                      DropdownMenuItem(
                                value: service.uuid,
                                child: Text(service.uuid),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      _selectService(value);
                    }
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final preset in bleConnectionPresets)
                      ActionChip(
                        label: Text(preset.name),
                        onPressed: () => _applyPreset(preset),
                      ),
                  ],
                ),
                _characteristicDropdown(
                  label: 'Write characteristic',
                  selectedUuid: _selectedWriteUuid,
                  isWritable: true,
                  onChanged: (value) =>
                      setState(() => _selectedWriteUuid = value),
                ),
                _characteristicDropdown(
                  label: 'Notify/read characteristic',
                  selectedUuid: _selectedNotifyUuid,
                  isWritable: false,
                  onChanged: (value) =>
                      setState(() => _selectedNotifyUuid = value),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _isLoading ? null : _saveBleProfile,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save BLE device to this project'),
                ),
              ],
            ],
          ] else ...[
            if (!classicAvailable)
              const ListTile(
                title: Text('Bluetooth Classic SPP is Android-only'),
                subtitle: Text('Use Bluetooth LE on this platform.'),
              ),
            FilledButton.icon(
              onPressed: !classicAvailable || _isLoading
                  ? null
                  : _loadClassicDevices,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh paired devices'),
            ),
            if (_isLoading) const LinearProgressIndicator(),
            if (classicAvailable && _pairedDevices.isEmpty && !_isLoading)
              const ListTile(
                title: Text('No paired devices loaded'),
                subtitle: Text('Pair a device and refresh this list.'),
              ),
            if (classicAvailable)
              for (final device in _pairedDevices)
                ListTile(
                  leading: const Icon(Icons.bluetooth_connected),
                  title: Text(device.name),
                  subtitle: Text(device.address),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _selectClassicDevice(device),
                ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const Divider(height: 32),
          Text(
            'Saved Bluetooth devices',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          projects.when(
            data: (items) => _savedProfiles(items),
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text('Could not load saved profiles: $error'),
          ),
        ],
      ),
    );
  }

  Widget _characteristicDropdown({
    required String label,
    required String? selectedUuid,
    required bool isWritable,
    required ValueChanged<String?> onChanged,
  }) {
    final serviceUuid = _selectedServiceUuid;
    final service = _discoveredServices.where(
      (item) => item.uuid == serviceUuid,
    );
    final characteristics = service.isEmpty
        ? const <BleCharacteristicInfo>[]
        : service.first.characteristics.where((item) {
            return isWritable
                ? item.isWritableWithResponse || item.isWritableWithoutResponse
                : item.isNotifiable || item.isIndicatable;
          }).toList();
    return DropdownButtonFormField<String>(
      initialValue: characteristics.any(
        (item) => item.uuid == selectedUuid,
      )
          ? selectedUuid
          : null,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final characteristic in characteristics)
          DropdownMenuItem(
            value: characteristic.uuid,
            child: Text(characteristic.uuid),
          ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _savedProfiles(List<Project> projects) {
    final profiles = <(Project, ConnectionProfile)>[
      for (final project in projects)
        if (project.connectionProfile case final profile?
            when profile.type == widget.type &&
                ((profile.deviceId?.isNotEmpty ?? false) ||
                    (profile.address?.isNotEmpty ?? false)))
          (project, profile),
    ];
    if (profiles.isEmpty) {
      return const ListTile(
        title: Text('No saved devices for this transport'),
        subtitle: Text('Choose a device above to save it to a project.'),
      );
    }
    return Column(
      children: [
        for (final (project, profile) in profiles)
          ListTile(
            leading: const Icon(Icons.bookmark_outline),
            title: Text(profile.address ?? profile.deviceId ?? 'Saved device'),
            subtitle: Text(
              '${project.name} · ${profile.deviceId ?? profile.address}',
            ),
            onTap: () => Navigator.of(context).pop(
              profile.copyWith(
                credentials: widget.initialProfile?.credentials ?? const {},
              ),
            ),
          ),
      ],
    );
  }
}
