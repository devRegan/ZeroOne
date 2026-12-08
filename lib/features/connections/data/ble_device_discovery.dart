import 'dart:async';

import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class BleCharacteristicInfo {
  const BleCharacteristicInfo({
    required this.uuid,
    required this.isWritableWithResponse,
    required this.isWritableWithoutResponse,
    required this.isNotifiable,
    required this.isIndicatable,
  });

  final String uuid;
  final bool isWritableWithResponse;
  final bool isWritableWithoutResponse;
  final bool isNotifiable;
  final bool isIndicatable;
}

class BleServiceInfo {
  const BleServiceInfo({required this.uuid, required this.characteristics});

  final String uuid;
  final List<BleCharacteristicInfo> characteristics;
}

class BleDeviceDiscovery {
  const BleDeviceDiscovery(this.client);

  final FlutterReactiveBle client;

  Stream<DiscoveredDevice> scan({String? advertisedServiceUuid}) {
    final serviceUuid = advertisedServiceUuid?.trim();
    return client.scanForDevices(
      withServices: serviceUuid == null || serviceUuid.isEmpty
          ? const []
          : [Uuid.parse(serviceUuid)],
      scanMode: ScanMode.lowLatency,
    );
  }

  Future<List<BleServiceInfo>> discoverServices(String deviceId) async {
    final connected = Completer<void>();
    final subscription = client
        .connectToDevice(
          id: deviceId,
          connectionTimeout: const Duration(seconds: 20),
        )
        .listen(
          (update) {
            switch (update.connectionState) {
              case DeviceConnectionState.connected:
                if (!connected.isCompleted) {
                  connected.complete();
                }
              case DeviceConnectionState.disconnected:
                if (!connected.isCompleted) {
                  connected.completeError(
                    StateError('The BLE device disconnected before discovery.'),
                  );
                }
              case DeviceConnectionState.connecting:
              case DeviceConnectionState.disconnecting:
                break;
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!connected.isCompleted) {
              connected.completeError(error, stackTrace);
            }
          },
        );
    try {
      await connected.future.timeout(const Duration(seconds: 25));
      await client.discoverAllServices(deviceId);
      final services = await client.getDiscoveredServices(deviceId);
      return services
          .map(
            (service) => BleServiceInfo(
              uuid: service.id.expanded.toString().toLowerCase(),
              characteristics: service.characteristics
                  .map(
                    (characteristic) => BleCharacteristicInfo(
                      uuid: characteristic.id.expanded.toString().toLowerCase(),
                      isWritableWithResponse:
                          characteristic.isWritableWithResponse,
                      isWritableWithoutResponse:
                          characteristic.isWritableWithoutResponse,
                      isNotifiable: characteristic.isNotifiable,
                      isIndicatable: characteristic.isIndicatable,
                    ),
                  )
                  .toList(growable: false),
            ),
          )
          .toList(growable: false);
    } finally {
      await subscription.cancel();
    }
  }
}
