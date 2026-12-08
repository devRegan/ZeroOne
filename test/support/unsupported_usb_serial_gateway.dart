import 'package:usb_serial_next/usb_serial_next.dart';

import 'package:maker_hub/features/connections/data/usb_serial_gateway.dart';

class UnsupportedUsbSerialGateway implements UsbSerialGateway {
  const UnsupportedUsbSerialGateway();

  @override
  bool get isSupported => false;

  @override
  Stream<UsbDeviceEvent> get deviceEvents => const Stream.empty();

  @override
  Future<UsbDevice?> getLaunchDevice() async => null;

  @override
  Future<List<UsbDevice>> listDevices() async => const [];

  @override
  Future<bool> requestPermission(UsbDevice device) async => false;

  @override
  Future<UsbSerialPortHandle> open(
    UsbDevice device, {
    required int portIndex,
    required SerialConfig config,
  }) async => throw UnsupportedError('USB serial is unavailable in this test.');
}
