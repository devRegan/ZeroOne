import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usb_serial_next/usb_serial_next.dart';

import '../../../core/logging/app_logger.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/providers/project_providers.dart';
import '../data/usb_serial_device_connection_factory.dart';
import '../domain/device_connection.dart' as device_connection;
import '../providers/connection_providers.dart';

class UsbSerialAutoConnectObserver extends ConsumerStatefulWidget {
  const UsbSerialAutoConnectObserver({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<UsbSerialAutoConnectObserver> createState() =>
      _UsbSerialAutoConnectObserverState();
}

class _UsbSerialAutoConnectObserverState
    extends ConsumerState<UsbSerialAutoConnectObserver> {
  StreamSubscription<UsbDeviceEvent>? _deviceEvents;
  final Set<String> _devicesBeingHandled = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_start());
    });
  }

  @override
  void dispose() {
    unawaited(_deviceEvents?.cancel());
    super.dispose();
  }

  Future<void> _start() async {
    final gateway = ref.read(usbSerialGatewayProvider);
    if (!gateway.isSupported) {
      return;
    }

    try {
      _deviceEvents = gateway.deviceEvents.listen(
        (event) {
          switch (event) {
            case UsbDeviceAttached(:final device):
              unawaited(_connectIfConfigured(device));
            case UsbDeviceDetached():
              break;
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          appLogger.e(
            'USB device monitoring failed.',
            error: error,
            stackTrace: stackTrace,
          );
        },
      );
      final launchDevice = await gateway.getLaunchDevice();
      if (mounted && launchDevice != null) {
        await _connectIfConfigured(launchDevice);
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not start USB auto-connect monitoring.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _connectIfConfigured(UsbDevice device) async {
    if (!mounted || !_devicesBeingHandled.add(device.deviceName)) {
      return;
    }
    try {
      final gateway = ref.read(usbSerialGatewayProvider);
      final projects = await ref.read(projectsProvider.future);
      if (!mounted) {
        return;
      }
      final candidates = projects
          .where((project) {
            final profile = project.connectionProfile;
            return profile != null &&
                profile.type == ConnectionType.usbSerial &&
                  device.isSerial &&
                profile.autoConnectOnAttach &&
                profile.usbVendorId == device.vendorId &&
                profile.usbProductId == device.productId;
          })
          .toList(growable: false);
      if (candidates.isEmpty) {
        return;
      }

      var selectedDevice = device;
      if (device.serialNumber == null &&
          candidates.any(
            (project) => project.connectionProfile!.usbSerialNumber != null,
          )) {
        final granted = await gateway.requestPermission(device);
        if (!mounted) {
          return;
        }
        if (!granted) {
          appLogger.w('USB auto-connect was skipped because access was denied.');
          return;
        }
        final refreshedDevices = await gateway.listDevices();
        if (!mounted) {
          return;
        }
        for (final candidate in refreshedDevices) {
          if (candidate.deviceName == device.deviceName &&
              candidate.vendorId == device.vendorId &&
              candidate.productId == device.productId) {
            selectedDevice = candidate;
            break;
          }
        }
      }

      final matchingProjects = candidates.where((project) {
        final profile = project.connectionProfile!;
        return usbDeviceMatchesProfile(profile, selectedDevice);
      }).toList(growable: false);
      if (matchingProjects.length != 1) {
        appLogger.w(
          matchingProjects.isEmpty
              ? 'No saved USB serial profile matched ${device.vidPid}.'
              : 'USB auto-connect is ambiguous for ${device.vidPid}; '
                    'select a unique device profile.',
        );
        return;
      }

      final project = matchingProjects.single;
      final status = ref.read(connectionManagerProvider)[project.id]?.state;
      if (status == device_connection.ConnectionState.connected ||
          status == device_connection.ConnectionState.connecting ||
          status == device_connection.ConnectionState.reconnecting) {
        return;
      }
      await ref
          .read(connectionManagerProvider.notifier)
          .connect(
            project.id,
            project.connectionProfile!,
            protocolSettings: project.protocolSettings,
          );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not auto-connect USB device ${device.vidPid}.',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _devicesBeingHandled.remove(device.deviceName);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
