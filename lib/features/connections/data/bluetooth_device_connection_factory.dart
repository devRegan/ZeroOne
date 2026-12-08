import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_reactive_ble/flutter_reactive_ble.dart' as ble;

import '../../../core/logging/app_logger.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../domain/device_connection.dart';
import '../domain/device_connection_factory.dart';
import 'classic_bluetooth_service.dart';
import 'line_buffered_reader.dart';
import 'mock_connection_factory.dart';

final class BluetoothDeviceConnectionFactory
    implements DeviceConnectionFactory {
  const BluetoothDeviceConnectionFactory({
    required this.bleClientProvider,
    required this.classicService,
    this.mockFactory = const MockConnectionFactory(),
  });

  final ble.FlutterReactiveBle Function() bleClientProvider;
  final ClassicBluetoothService classicService;
  final MockConnectionFactory mockFactory;

  @override
  DeviceConnection create(ConnectionProfile profile) => switch (profile.type) {
    ConnectionType.mock => mockFactory.create(profile),
    ConnectionType.ble => BleDeviceConnection(
      profile: profile,
      bleClient: bleClientProvider(),
    ),
    ConnectionType.bluetoothClassic => ClassicDeviceConnection(
      profile: profile,
      service: classicService,
    ),
    _ => throw UnsupportedError(
      'The ${profile.type.label} transport is not available yet.',
    ),
  };
}

final class BleDeviceConnection implements DeviceConnection {
  BleDeviceConnection({
    required this.profile,
    required this.bleClient,
  });

  static const requestedMtu = 247;

  final ConnectionProfile profile;
  final ble.FlutterReactiveBle bleClient;
  final StreamController<Uint8List> _incoming =
      StreamController<Uint8List>.broadcast(sync: true);
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast(sync: true);
  final LineBufferedReader _lineReader = LineBufferedReader();

  StreamSubscription<ble.ConnectionStateUpdate>? _connectionSubscription;
  StreamSubscription<List<int>>? _notificationSubscription;
  late ble.QualifiedCharacteristic _writeCharacteristic;
  late ble.QualifiedCharacteristic _notifyCharacteristic;
  int _maxWriteBytes = 20;
  bool _writeSupportsResponse = false;
  bool _writeSupportsWithoutResponse = false;
  bool _connected = false;
  bool _disposed = false;

  @override
  ConnectionType get type => ConnectionType.ble;

  @override
  Stream<Uint8List> get incoming => _incoming.stream;

  @override
  Stream<ConnectionState> get state => _state.stream;

  @override
  Future<void> connect() async {
    _ensureNotDisposed();
    final deviceId = _required(profile.deviceId, 'BLE device ID');
    final serviceId = ble.Uuid.parse(
      _required(profile.serviceUuid, 'BLE service UUID'),
    );
    final writeId = ble.Uuid.parse(
      _required(
        profile.writeCharacteristicUuid,
        'BLE write characteristic UUID',
      ),
    );
    final notifyId = ble.Uuid.parse(
      _required(
        profile.notifyCharacteristicUuid,
        'BLE notify characteristic UUID',
      ),
    );

    _emitState(ConnectionState.connecting);
    final connected = Completer<void>();
    _connectionSubscription = bleClient
        .connectToDevice(
          id: deviceId,
          servicesWithCharacteristicsToDiscover: {
            serviceId: [writeId, notifyId],
          },
          connectionTimeout: const Duration(seconds: 20),
        )
        .listen(
          (update) {
            switch (update.connectionState) {
              case ble.DeviceConnectionState.connected:
                _connected = true;
                _emitState(ConnectionState.connected);
                if (!connected.isCompleted) {
                  connected.complete();
                }
              case ble.DeviceConnectionState.connecting:
                _emitState(ConnectionState.connecting);
              case ble.DeviceConnectionState.disconnecting:
                _emitState(ConnectionState.disconnecting);
              case ble.DeviceConnectionState.disconnected:
                _connected = false;
                if (!connected.isCompleted) {
                  connected.completeError(
                    StateError('The BLE device disconnected during connection.'),
                  );
                } else if (!_disposed) {
                  _emitState(ConnectionState.disconnected);
                }
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!connected.isCompleted) {
              connected.completeError(error, stackTrace);
            } else {
              _emitState(ConnectionState.error);
              appLogger.e(
                'BLE connection stream failed.',
                error: error,
                stackTrace: stackTrace,
              );
            }
          },
        );

    try {
      await connected.future.timeout(const Duration(seconds: 25));
      final services = await bleClient.getDiscoveredServices(deviceId);
      final service = services.where((item) => item.id == serviceId);
      if (service.isEmpty) {
        throw StateError('The selected BLE service was not discovered.');
      }
      final characteristics = service.first.characteristics;
      final write = characteristics.where(
        (item) => item.id == writeId,
      );
      final notify = characteristics.where(
        (item) => item.id == notifyId,
      );
      if (write.isEmpty ||
          !(write.first.isWritableWithResponse ||
              write.first.isWritableWithoutResponse)) {
        throw StateError('The selected BLE characteristic cannot be written.');
      }
      if (notify.isEmpty ||
          !(notify.first.isNotifiable || notify.first.isIndicatable)) {
        throw StateError(
          'The selected BLE characteristic cannot send notifications.',
        );
      }
      _writeCharacteristic = ble.QualifiedCharacteristic(
        deviceId: deviceId,
        serviceId: serviceId,
        characteristicId: writeId,
      );
      _writeSupportsResponse = write.first.isWritableWithResponse;
      _writeSupportsWithoutResponse = write.first.isWritableWithoutResponse;
      _notifyCharacteristic = ble.QualifiedCharacteristic(
        deviceId: deviceId,
        serviceId: serviceId,
        characteristicId: notifyId,
      );
      try {
        final mtu = await bleClient.requestMtu(
          deviceId: deviceId,
          mtu: requestedMtu,
        );
        _maxWriteBytes = (mtu - 3).clamp(20, 512).toInt();
      } catch (error, stackTrace) {
        _maxWriteBytes = 20;
        appLogger.w(
          'BLE MTU negotiation failed; using the default 20-byte payload.',
          error: error,
          stackTrace: stackTrace,
        );
      }
      _notificationSubscription = bleClient
          .subscribeToCharacteristic(_notifyCharacteristic)
          .listen(
            _receive,
            onError: (Object error, StackTrace stackTrace) {
              _emitState(ConnectionState.error);
              appLogger.e(
                'BLE notification stream failed.',
                error: error,
                stackTrace: stackTrace,
              );
            },
          );
    } catch (error, stackTrace) {
      await _connectionSubscription?.cancel();
      _connectionSubscription = null;
      _connected = false;
      _emitState(ConnectionState.error);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  @override
  Future<void> disconnect() async {
    if (_disposed) {
      return;
    }
    _emitState(ConnectionState.disconnecting);
    try {
      await _notificationSubscription?.cancel();
    } finally {
      _notificationSubscription = null;
      try {
        await _connectionSubscription?.cancel();
      } finally {
        _connectionSubscription = null;
        _connected = false;
        await _closeStreams();
      }
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    if (!_connected || _disposed) {
      throw StateError('The BLE device is not connected.');
    }
    for (var offset = 0; offset < data.length; offset += _maxWriteBytes) {
      final end = (offset + _maxWriteBytes).clamp(0, data.length).toInt();
      final chunk = data.sublist(offset, end);
      final withResponse =
          (profile.writeWithResponse && _writeSupportsResponse) ||
          !_writeSupportsWithoutResponse;
      if (withResponse) {
        await bleClient.writeCharacteristicWithResponse(
          _writeCharacteristic,
          value: chunk,
        );
      } else {
        await bleClient.writeCharacteristicWithoutResponse(
          _writeCharacteristic,
          value: chunk,
        );
      }
    }
  }

  void _receive(List<int> data) {
    try {
      for (final line in _lineReader.add(Uint8List.fromList(data))) {
        _incoming.add(line);
      }
    } catch (error, stackTrace) {
      _emitState(ConnectionState.error);
      appLogger.e(
        'Could not buffer BLE notification data.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _emitState(ConnectionState value) {
    if (!_state.isClosed) {
      _state.add(value);
    }
  }

  Future<void> _closeStreams() async {
    final remainder = _lineReader.finish();
    if (remainder != null && !_incoming.isClosed) {
      _incoming.add(remainder);
    }
    _emitState(ConnectionState.disconnected);
    _disposed = true;
    await _incoming.close();
    await _state.close();
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('The BLE connection has been disposed.');
    }
  }

  String _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      throw StateError('$label must be selected before connecting.');
    }
    return value.trim();
  }
}

final class ClassicDeviceConnection implements DeviceConnection {
  ClassicDeviceConnection({
    required this.profile,
    required this.service,
  });

  static const defaultSppUuid = '00001101-0000-1000-8000-00805F9B34FB';

  final ConnectionProfile profile;
  final ClassicBluetoothService service;
  final StreamController<Uint8List> _incoming =
      StreamController<Uint8List>.broadcast(sync: true);
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast(sync: true);
  final LineBufferedReader _lineReader = LineBufferedReader();

  StreamSubscription<Map<Object?, Object?>>? _eventSubscription;
  Completer<void>? _connected;
  String? _deviceAddress;
  bool _isConnected = false;
  bool _disposed = false;

  @override
  ConnectionType get type => ConnectionType.bluetoothClassic;

  @override
  Stream<Uint8List> get incoming => _incoming.stream;

  @override
  Stream<ConnectionState> get state => _state.stream;

  @override
  Future<void> connect() async {
    if (_disposed) {
      throw StateError('The Bluetooth Classic connection has been disposed.');
    }
    final address = profile.deviceId ?? profile.address;
    if (address == null || address.trim().isEmpty) {
      throw StateError('Select a paired Bluetooth device before connecting.');
    }
    final deviceAddress = address.trim();
    _deviceAddress = deviceAddress;
    _emitState(ConnectionState.connecting);
    _connected = Completer<void>();
    _eventSubscription = service.events.listen(
      _onEvent,
      onError: (Object error, StackTrace stackTrace) {
        if (!(_connected?.isCompleted ?? true)) {
          _connected!.completeError(error, stackTrace);
        } else {
          _emitState(ConnectionState.error);
        }
      },
    );
    try {
      final serviceUuid = profile.serviceUuid?.trim();
      await service.connect(
        deviceAddress,
        serviceUuid == null || serviceUuid.isEmpty
            ? defaultSppUuid
            : serviceUuid,
      );
      await _connected!.future.timeout(const Duration(seconds: 20));
    } catch (error, stackTrace) {
      await _eventSubscription?.cancel();
      _eventSubscription = null;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  @override
  Future<void> disconnect() async {
    if (_disposed) {
      return;
    }
    _emitState(ConnectionState.disconnecting);
    final address = _deviceAddress ?? profile.deviceId ?? profile.address;
    try {
      await _eventSubscription?.cancel();
    } finally {
      _eventSubscription = null;
      try {
        if (address != null) {
          await service.disconnect(address);
        }
      } finally {
        _isConnected = false;
        await _closeStreams();
      }
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    if (!_isConnected || _disposed) {
      throw StateError('The Bluetooth Classic device is not connected.');
    }
    const chunkSize = 512;
    for (var offset = 0; offset < data.length; offset += chunkSize) {
      final end = (offset + chunkSize).clamp(0, data.length).toInt();
      final address = _deviceAddress;
      if (address == null) {
        throw StateError('The Bluetooth Classic device is not connected.');
      }
      await service.write(address, data.sublist(offset, end));
    }
  }

  void _onEvent(Map<Object?, Object?> event) {
    if (event['address'] != _deviceAddress) {
      return;
    }
    switch (event['type']) {
      case 'data':
        final bytes = event['bytes'];
        if (bytes is! List<int>) {
          _emitState(ConnectionState.error);
          return;
        }
        try {
          for (final line in _lineReader.add(Uint8List.fromList(bytes))) {
            _incoming.add(line);
          }
        } catch (error, stackTrace) {
          _emitState(ConnectionState.error);
          appLogger.e(
            'Could not buffer Bluetooth Classic data.',
            error: error,
            stackTrace: stackTrace,
          );
        }
      case 'state':
        if (event['state'] == 'connected') {
          _isConnected = true;
          _emitState(ConnectionState.connected);
          if (!(_connected?.isCompleted ?? true)) {
            _connected!.complete();
          }
        } else if (event['state'] == 'disconnected') {
          _isConnected = false;
          _emitState(ConnectionState.disconnected);
        }
      case 'error':
        final message = event['message'];
        _emitState(ConnectionState.error);
        if (!(_connected?.isCompleted ?? true)) {
          _connected!.completeError(
            StateError(message is String ? message : 'Bluetooth read failed.'),
          );
        }
    }
  }

  void _emitState(ConnectionState value) {
    if (!_state.isClosed) {
      _state.add(value);
    }
  }

  Future<void> _closeStreams() async {
    final remainder = _lineReader.finish();
    if (remainder != null && !_incoming.isClosed) {
      _incoming.add(remainder);
    }
    _emitState(ConnectionState.disconnected);
    _disposed = true;
    await _incoming.close();
    await _state.close();
  }
}
