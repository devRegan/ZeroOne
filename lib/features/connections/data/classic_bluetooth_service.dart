import 'package:flutter/services.dart';

class PairedBluetoothDevice {
  const PairedBluetoothDevice({required this.name, required this.address});

  final String name;
  final String address;
}

class ClassicBluetoothService {
  const ClassicBluetoothService();

  static const _methods = MethodChannel(
    'com.zeroone.makerhub/bluetooth_classic',
  );
  static const _events = EventChannel(
    'com.zeroone.makerhub/bluetooth_classic/events',
  );

  Stream<Map<Object?, Object?>> get events =>
      _events.receiveBroadcastStream().map((event) {
        if (event is! Map) {
          throw const FormatException('Invalid Bluetooth event.');
        }
        return Map<Object?, Object?>.from(event);
      });

  Future<List<PairedBluetoothDevice>> pairedDevices() async {
    final devices = await _methods.invokeListMethod<Object?>('pairedDevices');
    if (devices == null) {
      return const [];
    }
    return devices
        .map((item) {
          if (item is! Map ||
              item['name'] is! String ||
              item['address'] is! String) {
            throw const FormatException('Invalid paired Bluetooth device.');
          }
          return PairedBluetoothDevice(
            name: item['name'] as String,
            address: item['address'] as String,
          );
        })
        .toList(growable: false);
  }

  Future<void> connect(String address, String serviceUuid) =>
      _methods.invokeMethod<void>('connect', {
        'address': address,
        'serviceUuid': serviceUuid,
      });

  Future<void> write(String address, Uint8List bytes) => _methods
      .invokeMethod<void>('write', {'address': address, 'bytes': bytes});

  Future<void> disconnect(String address) =>
      _methods.invokeMethod<void>('disconnect', {'address': address});
}
