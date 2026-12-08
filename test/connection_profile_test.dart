import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';
import 'package:maker_hub/features/projects/domain/models/usb_serial_settings.dart';

void main() {
  test('reads older Bluetooth profiles and defaults write behavior', () {
    final profile = ConnectionProfile.fromJson({
      'type': 'ble',
      'deviceId': 'ble-device',
      'credentials': <String, String>{},
      'autoReconnect': true,
    });

    expect(profile.type, ConnectionType.ble);
    expect(profile.writeWithResponse, isTrue);
    expect(profile.serviceUuid, isNull);
    expect(profile.autoReconnect, isTrue);
  });

  test('round trips GATT settings and supports clearing nullable fields', () {
    const profile = ConnectionProfile(
      type: ConnectionType.ble,
      deviceId: 'ble-device',
      serviceUuid: 'service',
      writeCharacteristicUuid: 'write',
      notifyCharacteristicUuid: 'notify',
      writeWithResponse: false,
    );

    expect(ConnectionProfile.fromJson(profile.toJson()), profile);
    expect(profile.copyWith(serviceUuid: null).serviceUuid, isNull);
  });

  test('round trips Wi-Fi transport configuration', () {
    const profile = ConnectionProfile(
      type: ConnectionType.mqtt,
      address: 'esp32.local',
      port: 1883,
      mqttPublishTopic: 'zeroone/command',
      mqttSubscribeTopic: 'zeroone/response',
      mqttQos: 1,
      credentials: {'username': 'maker', 'password': 'secret'},
    );

    expect(ConnectionProfile.fromJson(profile.toJson()), profile);
  });

  test('older profiles receive safe Wi-Fi defaults', () {
    final profile = ConnectionProfile.fromJson({
      'type': 'http',
      'address': 'esp32.local',
    });

    expect(profile.httpMethod, 'GET');
    expect(profile.pollIntervalSeconds, 0);
    expect(profile.mqttQos, 0);
    expect(profile.localPort, isNull);
  });

  test('round trips USB serial settings and defaults older USB profiles', () {
    const profile = ConnectionProfile(
      type: ConnectionType.usbSerial,
      usbVendorId: 6790,
      usbProductId: 29987,
      usbSerialNumber: 'nano-1',
      usbPortIndex: 1,
      baudRate: 57600,
      usbDataBits: 7,
      usbParity: UsbSerialParity.even,
      usbStopBits: UsbSerialStopBits.onePointFive,
      usbDtr: false,
      usbRts: true,
      autoConnectOnAttach: true,
    );

    expect(ConnectionProfile.fromJson(profile.toJson()), profile);

    final oldProfile = ConnectionProfile.fromJson({'type': 'usb_serial'});
    expect(oldProfile.usbDataBits, 8);
    expect(oldProfile.usbParity, UsbSerialParity.none);
    expect(oldProfile.usbStopBits, UsbSerialStopBits.one);
    expect(oldProfile.usbDtr, isTrue);
    expect(oldProfile.usbRts, isFalse);
    expect(oldProfile.autoConnectOnAttach, isFalse);
  });
}
