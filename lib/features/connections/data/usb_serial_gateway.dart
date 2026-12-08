import 'dart:typed_data';

import 'package:usb_serial_next/usb_serial_next.dart';

abstract interface class UsbSerialGateway {
  bool get isSupported;

  Stream<UsbDeviceEvent> get deviceEvents;

  Future<List<UsbDevice>> listDevices();

  Future<UsbDevice?> getLaunchDevice();

  Future<bool> requestPermission(UsbDevice device);

  Future<UsbSerialPortHandle> open(
    UsbDevice device, {
    required int portIndex,
    required SerialConfig config,
  });
}

abstract interface class UsbSerialPortHandle {
  Stream<Uint8List> get input;

  Future<void> write(List<int> data);

  Future<void> setDtr(bool value);

  Future<void> setRts(bool value);

  Future<void> close();
}

class PluginUsbSerialGateway implements UsbSerialGateway {
  PluginUsbSerialGateway({UsbSerial? usbSerial})
    : _usbSerial = usbSerial ?? UsbSerial.instance;

  final UsbSerial _usbSerial;

  @override
  bool get isSupported => UsbSerial.isSupported;

  @override
  Stream<UsbDeviceEvent> get deviceEvents => _usbSerial.deviceEvents;

  @override
  Future<List<UsbDevice>> listDevices() => _usbSerial.listDevices();

  @override
  Future<UsbDevice?> getLaunchDevice() => _usbSerial.getLaunchDevice();

  @override
  Future<bool> requestPermission(UsbDevice device) =>
      _usbSerial.requestPermission(device);

  @override
  Future<UsbSerialPortHandle> open(
    UsbDevice device, {
    required int portIndex,
    required SerialConfig config,
  }) async {
    final port = await _usbSerial.open(
      device,
      portIndex: portIndex,
      config: config,
    );
    return _PluginUsbSerialPortHandle(port);
  }
}

class _PluginUsbSerialPortHandle implements UsbSerialPortHandle {
  const _PluginUsbSerialPortHandle(this._port);

  final UsbSerialPort _port;

  @override
  Stream<Uint8List> get input => _port.input;

  @override
  Future<void> write(List<int> data) => _port.write(data);

  @override
  Future<void> setDtr(bool value) => _port.setDtr(value);

  @override
  Future<void> setRts(bool value) => _port.setRts(value);

  @override
  Future<void> close() => _port.close();
}
