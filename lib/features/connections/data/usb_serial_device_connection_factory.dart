import 'dart:async';
import 'dart:typed_data';

import 'package:usb_serial_next/usb_serial_next.dart' as usb;

import '../../../core/logging/app_logger.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/domain/models/usb_serial_settings.dart';
import '../domain/device_connection.dart';
import '../domain/device_connection_factory.dart';
import 'usb_serial_gateway.dart';

final class UsbSerialDeviceConnectionFactory
    implements DeviceConnectionFactory {
  const UsbSerialDeviceConnectionFactory({required this.gateway});

  final UsbSerialGateway gateway;

  @override
  DeviceConnection create(ConnectionProfile profile) {
    if (profile.type != ConnectionType.usbSerial) {
      throw UnsupportedError(
        'The ${profile.type.label} transport is not a USB serial connection.',
      );
    }
    return UsbSerialDeviceConnection(profile: profile, gateway: gateway);
  }
}

final class UsbSerialDeviceConnection
    implements DeviceConnection, UsbSerialLineControl {
  UsbSerialDeviceConnection({required this.profile, required this.gateway});

  final ConnectionProfile profile;
  final UsbSerialGateway gateway;
  final StreamController<Uint8List> _incoming =
      StreamController<Uint8List>.broadcast(sync: true);
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast(sync: true);

  StreamSubscription<Uint8List>? _inputSubscription;
  UsbSerialPortHandle? _port;
  bool _connected = false;
  bool _disposed = false;
  bool _inputFailed = false;

  @override
  ConnectionType get type => ConnectionType.usbSerial;

  @override
  Stream<Uint8List> get incoming => _incoming.stream;

  @override
  Stream<ConnectionState> get state => _state.stream;

  @override
  Future<void> connect() async {
    if (_disposed) {
      throw StateError('The USB serial connection has been disposed.');
    }
    if (!gateway.isSupported) {
      throw UnsupportedError('USB serial is supported on Android only.');
    }

    _emitState(ConnectionState.connecting);
    try {
      final device = await _findDevice();
      final port = await gateway.open(
        device,
        portIndex: profile.usbPortIndex,
        config: usbSerialConfigForProfile(profile),
      );
      _port = port;
      _inputSubscription = port.input.listen(
        _receive,
        onError: _handleInputError,
        onDone: _handleInputDone,
      );
      _connected = true;
      _emitState(ConnectionState.connected);
    } catch (error, stackTrace) {
      _emitState(ConnectionState.error);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  @override
  Future<void> disconnect() async {
    if (_disposed) {
      return;
    }
    final wasConnected = _connected;
    if (wasConnected) {
      _emitState(ConnectionState.disconnecting);
    }
    _disposed = true;
    _connected = false;
    try {
      await _inputSubscription?.cancel();
    } finally {
      _inputSubscription = null;
      try {
        await _port?.close();
      } finally {
        _port = null;
        if (wasConnected) {
          _emitState(ConnectionState.disconnected);
        }
        await _incoming.close();
        await _state.close();
      }
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    if (!_connected || _disposed) {
      throw StateError('The USB serial device is not connected.');
    }
    final port = _port;
    if (port == null) {
      throw StateError('The USB serial port is not open.');
    }
    await port.write(data);
  }

  @override
  Future<void> setDtr(bool value) =>
      _setControlLine('DTR', (port) => port.setDtr(value));

  @override
  Future<void> setRts(bool value) =>
      _setControlLine('RTS', (port) => port.setRts(value));

  Future<void> _setControlLine(
    String name,
    Future<void> Function(UsbSerialPortHandle port) update,
  ) async {
    final port = _port;
    if (!_connected || _disposed || port == null) {
      throw StateError('The USB serial device is not connected.');
    }
    try {
      await update(port);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not change USB serial $name.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<usb.UsbDevice> _findDevice() async {
    final vendorId = profile.usbVendorId;
    final productId = profile.usbProductId;
    if (vendorId == null || productId == null) {
      throw StateError('Select a USB serial device before connecting.');
    }

    var devices = await gateway.listDevices();
    var matches = devices.where(
      (device) => usbDeviceMatchesProfile(profile, device),
    );
    if (matches.length == 1) {
      return matches.single;
    }

    final candidates = devices
        .where(
          (device) =>
              device.isSerial &&
              device.vendorId == vendorId &&
              device.productId == productId,
        )
        .toList(growable: false);
    if (profile.usbSerialNumber != null && candidates.length == 1) {
      final granted = await gateway.requestPermission(candidates.single);
      if (!granted) {
        throw StateError('USB permission was not granted.');
      }
      devices = await gateway.listDevices();
      matches = devices.where(
        (device) => usbDeviceMatchesProfile(profile, device),
      );
      if (matches.length == 1) {
        return matches.single;
      }
    }

    if (candidates.isEmpty) {
      throw StateError('The selected USB serial device is not connected.');
    }
    if (candidates.length > 1 || profile.usbSerialNumber != null) {
      throw StateError(
        'Could not uniquely identify the selected USB serial device. '
        'Select it again while it is plugged in.',
      );
    }
    return candidates.single;
  }

  void _receive(Uint8List bytes) {
    if (!_incoming.isClosed) {
      _incoming.add(Uint8List.fromList(bytes));
    }
  }

  void _handleInputError(Object error, StackTrace stackTrace) {
    _inputFailed = true;
    _connected = false;
    if (error is usb.SerialException &&
        error.error == usb.SerialError.disconnected) {
      _emitState(ConnectionState.disconnected);
      return;
    }
    appLogger.e(
      'USB serial input failed.',
      error: error,
      stackTrace: stackTrace,
    );
    _emitState(ConnectionState.error);
  }

  void _handleInputDone() {
    if (!_disposed && !_inputFailed) {
      _connected = false;
      _emitState(ConnectionState.disconnected);
    }
  }

  void _emitState(ConnectionState value) {
    if (!_state.isClosed) {
      _state.add(value);
    }
  }
}

usb.SerialConfig usbSerialConfigForProfile(ConnectionProfile profile) {
  final parity = switch (profile.usbParity) {
    UsbSerialParity.none => usb.Parity.none,
    UsbSerialParity.odd => usb.Parity.odd,
    UsbSerialParity.even => usb.Parity.even,
    UsbSerialParity.mark => usb.Parity.mark,
    UsbSerialParity.space => usb.Parity.space,
  };
  final stopBits = switch (profile.usbStopBits) {
    UsbSerialStopBits.one => usb.StopBits.one,
    UsbSerialStopBits.onePointFive => usb.StopBits.onePointFive,
    UsbSerialStopBits.two => usb.StopBits.two,
  };
  return usb.SerialConfig(
    baudRate: profile.baudRate ?? 9600,
    dataBits: profile.usbDataBits,
    parity: parity,
    stopBits: stopBits,
    dtr: profile.usbDtr,
    rts: profile.usbRts,
  );
}

bool usbDeviceMatchesProfile(
  ConnectionProfile profile,
  usb.UsbDevice device, {
  bool allowMissingSerialNumber = false,
}) =>
    profile.type == ConnectionType.usbSerial &&
    device.isSerial &&
    profile.usbVendorId == device.vendorId &&
    profile.usbProductId == device.productId &&
    (profile.usbSerialNumber == null ||
        profile.usbSerialNumber == device.serialNumber ||
        (allowMissingSerialNumber && device.serialNumber == null));
