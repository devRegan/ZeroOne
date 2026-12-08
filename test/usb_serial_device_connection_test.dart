import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/connections/data/usb_serial_device_connection_factory.dart';
import 'package:maker_hub/features/connections/data/usb_serial_gateway.dart';
import 'package:maker_hub/features/connections/domain/device_connection.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';
import 'package:maker_hub/features/projects/domain/models/usb_serial_settings.dart';
import 'package:usb_serial_next/usb_serial_next.dart' as usb;

void main() {
  test('opens the selected USB device and exchanges bytes with configured UART',
      () async {
    final port = _FakeUsbSerialPort();
    final device = usb.UsbDevice(
      deviceName: '/dev/bus/usb/001/002',
      deviceId: 2,
      vendorId: 6790,
      productId: 29987,
      serialNumber: 'nano-1',
      driver: usb.UsbSerialDriver.ch34x,
      portCount: 1,
    );
    final gateway = _FakeUsbSerialGateway([device], port);
    const profile = ConnectionProfile(
      type: ConnectionType.usbSerial,
      usbVendorId: 6790,
      usbProductId: 29987,
      usbSerialNumber: 'nano-1',
      baudRate: 57600,
      usbDataBits: 7,
      usbParity: UsbSerialParity.even,
      usbStopBits: UsbSerialStopBits.onePointFive,
      usbDtr: true,
      usbRts: false,
    );
    final connection = UsbSerialDeviceConnection(
      profile: profile,
      gateway: gateway,
    );
    final received = <Uint8List>[];
    final states = <ConnectionState>[];
    final incomingSubscription = connection.incoming.listen(received.add);
    final stateSubscription = connection.state.listen(states.add);
    addTearDown(incomingSubscription.cancel);
    addTearDown(stateSubscription.cancel);
    addTearDown(connection.disconnect);

    await connection.connect();
    expect(states, contains(ConnectionState.connected));
    expect(gateway.openedDevice, device);
    expect(gateway.openedConfig?.baudRate, 57600);
    expect(gateway.openedConfig?.dataBits, 7);
    expect(gateway.openedConfig?.parity, usb.Parity.even);
    expect(gateway.openedConfig?.stopBits, usb.StopBits.onePointFive);
    expect(gateway.openedConfig?.dtr, isTrue);
    expect(gateway.openedConfig?.rts, isFalse);
    await connection.setDtr(false);
    await connection.setRts(true);
    expect(port.dtr, isFalse);
    expect(port.rts, isTrue);

    final payload = Uint8List.fromList([0x41, 0x00, 0x42]);
    await connection.send(payload);
    expect(port.written, payload);
    port.inputController.add(Uint8List.fromList([0x52, 0x58]));
    await Future<void>.delayed(Duration.zero);
    expect(received.single, [0x52, 0x58]);

    await connection.disconnect();
    expect(states, contains(ConnectionState.disconnected));
  });

  test('does not open when the selected USB device is absent', () async {
    final gateway = _FakeUsbSerialGateway([], _FakeUsbSerialPort());
    final connection = UsbSerialDeviceConnection(
      profile: const ConnectionProfile(
        type: ConnectionType.usbSerial,
        usbVendorId: 6790,
        usbProductId: 29987,
      ),
      gateway: gateway,
    );
    final states = <ConnectionState>[];
    final stateSubscription = connection.state.listen(states.add);
    addTearDown(stateSubscription.cancel);
    addTearDown(connection.disconnect);

    await expectLater(connection.connect(), throwsStateError);
    expect(gateway.openedDevice, isNull);
    expect(states, contains(ConnectionState.error));
  });

  test('requests USB permission to identify a stored serial number', () async {
    final unpermissionedDevice = usb.UsbDevice(
      deviceName: '/dev/bus/usb/001/003',
      deviceId: 3,
      vendorId: 6790,
      productId: 29987,
      driver: usb.UsbSerialDriver.ch34x,
      portCount: 1,
    );
    final permissionedDevice = usb.UsbDevice(
      deviceName: unpermissionedDevice.deviceName,
      deviceId: unpermissionedDevice.deviceId,
      vendorId: unpermissionedDevice.vendorId,
      productId: unpermissionedDevice.productId,
      serialNumber: 'nano-2',
      driver: usb.UsbSerialDriver.ch34x,
      portCount: 1,
    );
    final gateway = _FakeUsbSerialGateway(
      [unpermissionedDevice],
      _FakeUsbSerialPort(),
      devicesAfterPermission: [permissionedDevice],
    );
    final connection = UsbSerialDeviceConnection(
      profile: const ConnectionProfile(
        type: ConnectionType.usbSerial,
        usbVendorId: 6790,
        usbProductId: 29987,
        usbSerialNumber: 'nano-2',
      ),
      gateway: gateway,
    );
    addTearDown(connection.disconnect);

    await connection.connect();

    expect(gateway.permissionRequests, 1);
    expect(gateway.openedDevice?.serialNumber, 'nano-2');
  });
}

class _FakeUsbSerialGateway implements UsbSerialGateway {
  _FakeUsbSerialGateway(
    this.devices,
    this.port, {
    this.devicesAfterPermission,
  });

  final List<usb.UsbDevice> devices;
  final _FakeUsbSerialPort port;
  final List<usb.UsbDevice>? devicesAfterPermission;
  int permissionRequests = 0;
  usb.UsbDevice? openedDevice;
  usb.SerialConfig? openedConfig;

  @override
  bool get isSupported => true;

  @override
  Stream<usb.UsbDeviceEvent> get deviceEvents => const Stream.empty();

  @override
  Future<usb.UsbDevice?> getLaunchDevice() async => null;

  @override
  Future<List<usb.UsbDevice>> listDevices() async =>
      permissionRequests > 0 ? devicesAfterPermission ?? devices : devices;

  @override
  Future<bool> requestPermission(usb.UsbDevice device) async {
    permissionRequests++;
    return true;
  }

  @override
  Future<UsbSerialPortHandle> open(
    usb.UsbDevice device, {
    required int portIndex,
    required usb.SerialConfig config,
  }) async {
    openedDevice = device;
    openedConfig = config;
    return port;
  }
}

class _FakeUsbSerialPort implements UsbSerialPortHandle {
  final StreamController<Uint8List> inputController =
      StreamController<Uint8List>();
  final List<int> written = [];
  bool? dtr;
  bool? rts;

  @override
  Stream<Uint8List> get input => inputController.stream;

  @override
  Future<void> write(List<int> data) async => written.addAll(data);

  @override
  Future<void> setDtr(bool value) async => dtr = value;

  @override
  Future<void> setRts(bool value) async => rts = value;

  @override
  Future<void> close() => inputController.close();
}
