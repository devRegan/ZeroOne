import 'connection_type.dart';
import 'usb_serial_settings.dart';

const _unset = Object();

final class ConnectionProfile {
  const ConnectionProfile({
    required this.type,
    this.address,
    this.deviceId,
    this.port,
    this.localPort,
    this.baudRate,
    this.usbVendorId,
    this.usbProductId,
    this.usbSerialNumber,
    this.usbPortIndex = 0,
    this.usbDataBits = 8,
    this.usbParity = UsbSerialParity.none,
    this.usbStopBits = UsbSerialStopBits.one,
    this.usbDtr = true,
    this.usbRts = false,
    this.autoConnectOnAttach = false,
    this.serviceUuid,
    this.writeCharacteristicUuid,
    this.notifyCharacteristicUuid,
    this.writeWithResponse = true,
    this.httpMethod = 'GET',
    this.httpPollPath,
    this.pollIntervalSeconds = 0,
    this.mqttPublishTopic,
    this.mqttSubscribeTopic,
    this.mqttQos = 0,
    this.credentials = const {},
    this.autoReconnect = false,
  });

  final ConnectionType type;
  final String? address;
  final String? deviceId;
  final int? port;
  final int? localPort;
  final int? baudRate;
  final int? usbVendorId;
  final int? usbProductId;
  final String? usbSerialNumber;
  final int usbPortIndex;
  final int usbDataBits;
  final UsbSerialParity usbParity;
  final UsbSerialStopBits usbStopBits;
  final bool usbDtr;
  final bool usbRts;
  final bool autoConnectOnAttach;
  final String? serviceUuid;
  final String? writeCharacteristicUuid;
  final String? notifyCharacteristicUuid;
  final bool writeWithResponse;
  final String httpMethod;
  final String? httpPollPath;
  final int pollIntervalSeconds;
  final String? mqttPublishTopic;
  final String? mqttSubscribeTopic;
  final int mqttQos;
  final Map<String, String> credentials;
  final bool autoReconnect;

  ConnectionProfile copyWith({
    ConnectionType? type,
    Object? address = _unset,
    Object? deviceId = _unset,
    Object? port = _unset,
    Object? localPort = _unset,
    Object? baudRate = _unset,
    Object? usbVendorId = _unset,
    Object? usbProductId = _unset,
    Object? usbSerialNumber = _unset,
    int? usbPortIndex,
    int? usbDataBits,
    UsbSerialParity? usbParity,
    UsbSerialStopBits? usbStopBits,
    bool? usbDtr,
    bool? usbRts,
    bool? autoConnectOnAttach,
    Object? serviceUuid = _unset,
    Object? writeCharacteristicUuid = _unset,
    Object? notifyCharacteristicUuid = _unset,
    bool? writeWithResponse,
    String? httpMethod,
    Object? httpPollPath = _unset,
    int? pollIntervalSeconds,
    Object? mqttPublishTopic = _unset,
    Object? mqttSubscribeTopic = _unset,
    int? mqttQos,
    Map<String, String>? credentials,
    bool? autoReconnect,
  }) {
    return ConnectionProfile(
      type: type ?? this.type,
      address: identical(address, _unset) ? this.address : address as String?,
      deviceId: identical(deviceId, _unset)
          ? this.deviceId
          : deviceId as String?,
      port: identical(port, _unset) ? this.port : port as int?,
      localPort: identical(localPort, _unset)
          ? this.localPort
          : localPort as int?,
      baudRate: identical(baudRate, _unset) ? this.baudRate : baudRate as int?,
      usbVendorId: identical(usbVendorId, _unset)
          ? this.usbVendorId
          : usbVendorId as int?,
      usbProductId: identical(usbProductId, _unset)
          ? this.usbProductId
          : usbProductId as int?,
      usbSerialNumber: identical(usbSerialNumber, _unset)
          ? this.usbSerialNumber
          : usbSerialNumber as String?,
      usbPortIndex: usbPortIndex ?? this.usbPortIndex,
      usbDataBits: usbDataBits ?? this.usbDataBits,
      usbParity: usbParity ?? this.usbParity,
      usbStopBits: usbStopBits ?? this.usbStopBits,
      usbDtr: usbDtr ?? this.usbDtr,
      usbRts: usbRts ?? this.usbRts,
      autoConnectOnAttach: autoConnectOnAttach ?? this.autoConnectOnAttach,
      serviceUuid: identical(serviceUuid, _unset)
          ? this.serviceUuid
          : serviceUuid as String?,
      writeCharacteristicUuid: identical(writeCharacteristicUuid, _unset)
          ? this.writeCharacteristicUuid
          : writeCharacteristicUuid as String?,
      notifyCharacteristicUuid: identical(notifyCharacteristicUuid, _unset)
          ? this.notifyCharacteristicUuid
          : notifyCharacteristicUuid as String?,
      writeWithResponse: writeWithResponse ?? this.writeWithResponse,
      httpMethod: httpMethod ?? this.httpMethod,
      httpPollPath: identical(httpPollPath, _unset)
          ? this.httpPollPath
          : httpPollPath as String?,
      pollIntervalSeconds: pollIntervalSeconds ?? this.pollIntervalSeconds,
      mqttPublishTopic: identical(mqttPublishTopic, _unset)
          ? this.mqttPublishTopic
          : mqttPublishTopic as String?,
      mqttSubscribeTopic: identical(mqttSubscribeTopic, _unset)
          ? this.mqttSubscribeTopic
          : mqttSubscribeTopic as String?,
      mqttQos: mqttQos ?? this.mqttQos,
      credentials: credentials ?? this.credentials,
      autoReconnect: autoReconnect ?? this.autoReconnect,
    );
  }

  factory ConnectionProfile.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'];
    if (rawType is! String) {
      throw const FormatException('Connection profile type must be a string.');
    }
    final credentialsJson = json['credentials'];
    final credentials = <String, String>{};
    if (credentialsJson != null) {
      if (credentialsJson is! Map) {
        throw const FormatException(
          'Connection profile credentials must be an object.',
        );
      }
      for (final entry in credentialsJson.entries) {
        if (entry.key is! String || entry.value is! String) {
          throw const FormatException(
            'Connection profile credentials must contain strings.',
          );
        }
        credentials[entry.key as String] = entry.value as String;
      }
    }
    return ConnectionProfile(
      type: _connectionTypeFromJson(rawType),
      address: json['address'] as String?,
      deviceId: json['deviceId'] as String?,
      port: (json['port'] as num?)?.toInt(),
      localPort: (json['localPort'] as num?)?.toInt(),
      baudRate: (json['baudRate'] as num?)?.toInt(),
      usbVendorId: (json['usbVendorId'] as num?)?.toInt(),
      usbProductId: (json['usbProductId'] as num?)?.toInt(),
      usbSerialNumber: json['usbSerialNumber'] as String?,
      usbPortIndex: (json['usbPortIndex'] as num?)?.toInt() ?? 0,
      usbDataBits: (json['usbDataBits'] as num?)?.toInt() ?? 8,
      usbParity: _usbParityFromJson(json['usbParity'] as String? ?? 'none'),
      usbStopBits: _usbStopBitsFromJson(
        json['usbStopBits'] as String? ?? 'one',
      ),
      usbDtr: json['usbDtr'] as bool? ?? true,
      usbRts: json['usbRts'] as bool? ?? false,
      autoConnectOnAttach: json['autoConnectOnAttach'] as bool? ?? false,
      serviceUuid: json['serviceUuid'] as String?,
      writeCharacteristicUuid: json['writeCharacteristicUuid'] as String?,
      notifyCharacteristicUuid: json['notifyCharacteristicUuid'] as String?,
      writeWithResponse: json['writeWithResponse'] as bool? ?? true,
      httpMethod: json['httpMethod'] as String? ?? 'GET',
      httpPollPath: json['httpPollPath'] as String?,
      pollIntervalSeconds: (json['pollIntervalSeconds'] as num?)?.toInt() ?? 0,
      mqttPublishTopic: json['mqttPublishTopic'] as String?,
      mqttSubscribeTopic: json['mqttSubscribeTopic'] as String?,
      mqttQos: (json['mqttQos'] as num?)?.toInt() ?? 0,
      credentials: credentials,
      autoReconnect: json['autoReconnect'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': _connectionTypeToJson(type),
    'address': address,
    'deviceId': deviceId,
    'port': port,
    'localPort': localPort,
    'baudRate': baudRate,
    'usbVendorId': usbVendorId,
    'usbProductId': usbProductId,
    'usbSerialNumber': usbSerialNumber,
    'usbPortIndex': usbPortIndex,
    'usbDataBits': usbDataBits,
    'usbParity': usbParity.name,
    'usbStopBits': usbStopBits.name,
    'usbDtr': usbDtr,
    'usbRts': usbRts,
    'autoConnectOnAttach': autoConnectOnAttach,
    'serviceUuid': serviceUuid,
    'writeCharacteristicUuid': writeCharacteristicUuid,
    'notifyCharacteristicUuid': notifyCharacteristicUuid,
    'writeWithResponse': writeWithResponse,
    'httpMethod': httpMethod,
    'httpPollPath': httpPollPath,
    'pollIntervalSeconds': pollIntervalSeconds,
    'mqttPublishTopic': mqttPublishTopic,
    'mqttSubscribeTopic': mqttSubscribeTopic,
    'mqttQos': mqttQos,
    'credentials': credentials,
    'autoReconnect': autoReconnect,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectionProfile &&
          type == other.type &&
          address == other.address &&
          deviceId == other.deviceId &&
          port == other.port &&
          localPort == other.localPort &&
          baudRate == other.baudRate &&
          usbVendorId == other.usbVendorId &&
          usbProductId == other.usbProductId &&
          usbSerialNumber == other.usbSerialNumber &&
          usbPortIndex == other.usbPortIndex &&
          usbDataBits == other.usbDataBits &&
          usbParity == other.usbParity &&
          usbStopBits == other.usbStopBits &&
          usbDtr == other.usbDtr &&
          usbRts == other.usbRts &&
          autoConnectOnAttach == other.autoConnectOnAttach &&
          serviceUuid == other.serviceUuid &&
          writeCharacteristicUuid == other.writeCharacteristicUuid &&
          notifyCharacteristicUuid == other.notifyCharacteristicUuid &&
          writeWithResponse == other.writeWithResponse &&
          httpMethod == other.httpMethod &&
          httpPollPath == other.httpPollPath &&
          pollIntervalSeconds == other.pollIntervalSeconds &&
          mqttPublishTopic == other.mqttPublishTopic &&
          mqttSubscribeTopic == other.mqttSubscribeTopic &&
          mqttQos == other.mqttQos &&
          autoReconnect == other.autoReconnect &&
          _mapEquals(credentials, other.credentials);

  @override
  int get hashCode => Object.hash(
    type,
    address,
    deviceId,
    port,
    localPort,
    baudRate,
    Object.hash(
      usbVendorId,
      usbProductId,
      usbSerialNumber,
      usbPortIndex,
      usbDataBits,
      usbParity,
      usbStopBits,
      usbDtr,
      usbRts,
      autoConnectOnAttach,
    ),
    serviceUuid,
    writeCharacteristicUuid,
    notifyCharacteristicUuid,
    writeWithResponse,
    httpMethod,
    httpPollPath,
    pollIntervalSeconds,
    mqttPublishTopic,
    mqttSubscribeTopic,
    mqttQos,
    autoReconnect,
    Object.hashAllUnordered(
      credentials.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
  );

  @override
  String toString() =>
      'ConnectionProfile(type: $type, address: $address, deviceId: $deviceId, '
      'usbVendorId: $usbVendorId, usbProductId: $usbProductId, '
      'serviceUuid: $serviceUuid, writeCharacteristicUuid: '
      '$writeCharacteristicUuid, notifyCharacteristicUuid: '
      '$notifyCharacteristicUuid, autoReconnect: $autoReconnect)';
}

bool _mapEquals(Map<String, String> left, Map<String, String> right) =>
    left.length == right.length &&
    left.entries.every((entry) => right[entry.key] == entry.value);

UsbSerialParity _usbParityFromJson(String value) => switch (value) {
  'none' => UsbSerialParity.none,
  'odd' => UsbSerialParity.odd,
  'even' => UsbSerialParity.even,
  'mark' => UsbSerialParity.mark,
  'space' => UsbSerialParity.space,
  _ => throw FormatException('Unknown USB serial parity: $value'),
};

UsbSerialStopBits _usbStopBitsFromJson(String value) => switch (value) {
  'one' => UsbSerialStopBits.one,
  'onePointFive' => UsbSerialStopBits.onePointFive,
  'two' => UsbSerialStopBits.two,
  _ => throw FormatException('Unknown USB serial stop bits: $value'),
};

String _connectionTypeToJson(ConnectionType type) => switch (type) {
  ConnectionType.mock => 'mock',
  ConnectionType.bluetoothClassic => 'bluetooth_classic',
  ConnectionType.ble => 'ble',
  ConnectionType.wifiTcp => 'wifi_tcp',
  ConnectionType.wifiUdp => 'wifi_udp',
  ConnectionType.webSocket => 'web_socket',
  ConnectionType.http => 'http',
  ConnectionType.mqtt => 'mqtt',
  ConnectionType.usbSerial => 'usb_serial',
};

ConnectionType _connectionTypeFromJson(String value) => switch (value) {
  'mock' => ConnectionType.mock,
  'bluetooth_classic' => ConnectionType.bluetoothClassic,
  'ble' => ConnectionType.ble,
  'wifi_tcp' => ConnectionType.wifiTcp,
  'wifi_udp' => ConnectionType.wifiUdp,
  'web_socket' => ConnectionType.webSocket,
  'http' => ConnectionType.http,
  'mqtt' => ConnectionType.mqtt,
  'usb_serial' => ConnectionType.usbSerial,
  _ => throw FormatException('Unknown connection profile type: $value'),
};

abstract interface class $ConnectionProfileCopyWith<$Res> {
  factory $ConnectionProfileCopyWith(
    ConnectionProfile value,
    $Res Function(ConnectionProfile) then,
  ) = _$ConnectionProfileCopyWithImpl<$Res>;

  $Res call({
    Object? type,
    Object? address = _unset,
    Object? deviceId = _unset,
    Object? port = _unset,
    Object? localPort = _unset,
    Object? baudRate = _unset,
    Object? usbVendorId = _unset,
    Object? usbProductId = _unset,
    Object? usbSerialNumber = _unset,
    Object? usbPortIndex,
    Object? usbDataBits,
    Object? usbParity,
    Object? usbStopBits,
    Object? usbDtr,
    Object? usbRts,
    Object? autoConnectOnAttach,
    Object? serviceUuid = _unset,
    Object? writeCharacteristicUuid = _unset,
    Object? notifyCharacteristicUuid = _unset,
    Object? writeWithResponse,
    Object? httpMethod,
    Object? httpPollPath = _unset,
    Object? pollIntervalSeconds,
    Object? mqttPublishTopic = _unset,
    Object? mqttSubscribeTopic = _unset,
    Object? mqttQos,
    Object? credentials,
    Object? autoReconnect,
  });
}

final class _$ConnectionProfileCopyWithImpl<$Res>
    implements $ConnectionProfileCopyWith<$Res> {
  _$ConnectionProfileCopyWithImpl(this._profile, this._then);

  final ConnectionProfile _profile;
  final $Res Function(ConnectionProfile) _then;

  @override
  $Res call({
    Object? type,
    Object? address = _unset,
    Object? deviceId = _unset,
    Object? port = _unset,
    Object? localPort = _unset,
    Object? baudRate = _unset,
    Object? usbVendorId = _unset,
    Object? usbProductId = _unset,
    Object? usbSerialNumber = _unset,
    Object? usbPortIndex,
    Object? usbDataBits,
    Object? usbParity,
    Object? usbStopBits,
    Object? usbDtr,
    Object? usbRts,
    Object? autoConnectOnAttach,
    Object? serviceUuid = _unset,
    Object? writeCharacteristicUuid = _unset,
    Object? notifyCharacteristicUuid = _unset,
    Object? writeWithResponse,
    Object? httpMethod,
    Object? httpPollPath = _unset,
    Object? pollIntervalSeconds,
    Object? mqttPublishTopic = _unset,
    Object? mqttSubscribeTopic = _unset,
    Object? mqttQos,
    Object? credentials,
    Object? autoReconnect,
  }) => _then(
    _profile.copyWith(
      type: type as ConnectionType?,
      address: address,
      deviceId: deviceId,
      port: port,
      localPort: localPort,
      baudRate: baudRate,
      usbVendorId: usbVendorId,
      usbProductId: usbProductId,
      usbSerialNumber: usbSerialNumber,
      usbPortIndex: usbPortIndex as int?,
      usbDataBits: usbDataBits as int?,
      usbParity: usbParity as UsbSerialParity?,
      usbStopBits: usbStopBits as UsbSerialStopBits?,
      usbDtr: usbDtr as bool?,
      usbRts: usbRts as bool?,
      autoConnectOnAttach: autoConnectOnAttach as bool?,
      serviceUuid: serviceUuid,
      writeCharacteristicUuid: writeCharacteristicUuid,
      notifyCharacteristicUuid: notifyCharacteristicUuid,
      writeWithResponse: writeWithResponse as bool?,
      httpMethod: httpMethod as String?,
      httpPollPath: httpPollPath,
      pollIntervalSeconds: pollIntervalSeconds as int?,
      mqttPublishTopic: mqttPublishTopic,
      mqttSubscribeTopic: mqttSubscribeTopic,
      mqttQos: mqttQos as int?,
      credentials: credentials as Map<String, String>?,
      autoReconnect: autoReconnect as bool?,
    ),
  );
}
