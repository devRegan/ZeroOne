import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../domain/device_connection.dart';
import '../domain/device_connection_factory.dart';
import 'bluetooth_device_connection_factory.dart';
import 'usb_serial_device_connection_factory.dart';
import 'wifi_device_connection_factory.dart';

final class ProjectDeviceConnectionFactory implements DeviceConnectionFactory {
  const ProjectDeviceConnectionFactory({
    required this.bluetoothFactory,
    required this.wifiFactory,
    required this.usbSerialFactory,
  });

  final BluetoothDeviceConnectionFactory bluetoothFactory;
  final WifiDeviceConnectionFactory wifiFactory;
  final UsbSerialDeviceConnectionFactory usbSerialFactory;

  @override
  DeviceConnection create(ConnectionProfile profile) => switch (profile.type) {
    ConnectionType.wifiTcp ||
    ConnectionType.wifiUdp ||
    ConnectionType.webSocket ||
    ConnectionType.http ||
    ConnectionType.mqtt => wifiFactory.create(profile),
    ConnectionType.usbSerial => usbSerialFactory.create(profile),
    _ => bluetoothFactory.create(profile),
  };
}
