import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usb_serial_next/usb_serial_next.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/empty_state.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../providers/connection_providers.dart';

class UsbSerialDevicePicker extends ConsumerStatefulWidget {
  const UsbSerialDevicePicker({required this.initialProfile, super.key});

  final ConnectionProfile initialProfile;

  @override
  ConsumerState<UsbSerialDevicePicker> createState() =>
      _UsbSerialDevicePickerState();
}

class _UsbSerialDevicePickerState extends ConsumerState<UsbSerialDevicePicker> {
  StreamSubscription<UsbDeviceEvent>? _deviceEvents;
  List<UsbDevice> _devices = const [];
  String? _error;
  String? _requestingDevice;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final gateway = ref.read(usbSerialGatewayProvider);
    _deviceEvents = gateway.deviceEvents.listen(
      (_) => unawaited(_refresh()),
      onError: (Object error, StackTrace stackTrace) {
        appLogger.e(
          'USB device events failed.',
          error: error,
          stackTrace: stackTrace,
        );
        if (mounted) {
          setState(() => _error = 'Could not monitor USB devices: $error');
        }
      },
    );
    unawaited(_refresh());
  }

  @override
  void dispose() {
    unawaited(_deviceEvents?.cancel());
    super.dispose();
  }

  Future<void> _refresh() async {
    final gateway = ref.read(usbSerialGatewayProvider);
    if (!gateway.isSupported) {
      if (mounted) {
        setState(() {
          _devices = const [];
          _isLoading = false;
          _error = 'USB serial is available on Android only.';
        });
      }
      return;
    }
    try {
      final devices = await gateway.listDevices();
      if (!mounted) {
        return;
      }
      setState(() {
        _devices = devices.where((device) => device.isSerial).toList();
        _isLoading = false;
        _error = null;
      });
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not list USB serial devices.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Could not list USB devices: $error';
        });
      }
    }
  }

  Future<void> _selectDevice(UsbDevice device) async {
    setState(() {
      _requestingDevice = device.deviceName;
      _error = null;
    });
    try {
      final gateway = ref.read(usbSerialGatewayProvider);
      final granted = await gateway.requestPermission(device);
      if (!granted) {
        if (mounted) {
          setState(() => _error = 'USB access was not granted.');
        }
        return;
      }

      final refreshedDevices = await gateway.listDevices();
      UsbDevice? selected;
      for (final candidate in refreshedDevices) {
        if (candidate.isSerial &&
            candidate.deviceName == device.deviceName &&
            candidate.vendorId == device.vendorId &&
            candidate.productId == device.productId) {
          selected = candidate;
          break;
        }
      }
      if (selected == null) {
        throw StateError('The selected USB device was detached.');
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(
        widget.initialProfile.copyWith(
          usbVendorId: selected.vendorId,
          usbProductId: selected.productId,
          usbSerialNumber: selected.serialNumber?.trim().isNotEmpty == true
              ? selected.serialNumber!.trim()
              : null,
          usbPortIndex: 0,
        ),
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not select USB serial device.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _error = 'Could not select USB device: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _requestingDevice = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select USB serial device')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Connect an Arduino or USB-to-serial adapter using an OTG cable. '
            'Android will ask you to grant ZeroOne access to the selected device.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (_error != null) ...[
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 12),
          ],
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_devices.isEmpty)
            const EmptyState(
              title: 'No USB serial devices found',
              message:
                  'Plug in a supported board through USB OTG, then refresh.',
              icon: Icons.usb,
            )
          else
            for (final device in _devices)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.usb),
                  title: Text(
                    device.productName ??
                        device.manufacturerName ??
                        'USB serial device',
                  ),
                  subtitle: Text(
                    '${device.vidPid.toUpperCase()}'
                    ' · ${device.driver?.name ?? 'Unknown driver'}'
                    '${device.serialNumber == null ? '' : ' · SN ${device.serialNumber}'}'
                    '${device.portCount > 1 ? ' · ${device.portCount} ports' : ''}',
                  ),
                  trailing: _requestingDevice == device.deviceName
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _requestingDevice == null
                      ? () => _selectDevice(device)
                      : null,
                ),
              ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isLoading ? null : () => _refresh(),
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh devices'),
          ),
        ],
      ),
    );
  }
}
