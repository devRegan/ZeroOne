import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum ConnectionType {
  mock,
  bluetoothClassic,
  ble,
  wifiTcp,
  wifiUdp,
  webSocket,
  http,
  mqtt,
  usbSerial,
}

extension ConnectionTypeLabel on ConnectionType {
  String get label => switch (this) {
    ConnectionType.mock => 'Mock (development)',
    ConnectionType.bluetoothClassic => 'Bluetooth Classic',
    ConnectionType.ble => 'Bluetooth LE',
    ConnectionType.wifiTcp => 'Wi-Fi TCP',
    ConnectionType.wifiUdp => 'Wi-Fi UDP',
    ConnectionType.webSocket => 'WebSocket',
    ConnectionType.http => 'HTTP',
    ConnectionType.mqtt => 'MQTT',
    ConnectionType.usbSerial => 'USB serial',
  };
}
