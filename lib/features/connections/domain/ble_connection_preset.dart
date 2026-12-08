class BleConnectionPreset {
  const BleConnectionPreset({
    required this.name,
    required this.serviceUuid,
    required this.writeCharacteristicUuid,
    required this.notifyCharacteristicUuid,
  });

  final String name;
  final String serviceUuid;
  final String writeCharacteristicUuid;
  final String notifyCharacteristicUuid;
}

const bleConnectionPresets = [
  BleConnectionPreset(
    name: 'HM-10',
    serviceUuid: '0000FFE0-0000-1000-8000-00805F9B34FB',
    writeCharacteristicUuid: '0000FFE1-0000-1000-8000-00805F9B34FB',
    notifyCharacteristicUuid: '0000FFE1-0000-1000-8000-00805F9B34FB',
  ),
  BleConnectionPreset(
    name: 'ESP32 BLE UART / Nordic UART',
    serviceUuid: '6E400001-B5A3-F393-E0A9-E50E24DCCA9E',
    writeCharacteristicUuid: '6E400002-B5A3-F393-E0A9-E50E24DCCA9E',
    notifyCharacteristicUuid: '6E400003-B5A3-F393-E0A9-E50E24DCCA9E',
  ),
];
