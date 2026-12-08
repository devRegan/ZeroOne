import 'dart:typed_data';

import '../../projects/domain/models/connection_type.dart';

enum ConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
  reconnecting,
  error,
}

abstract class DeviceConnection {
  ConnectionType get type;

  Stream<Uint8List> get incoming;

  Stream<ConnectionState> get state;

  Future<void> connect();

  Future<void> disconnect();

  Future<void> send(Uint8List data);
}

abstract interface class UsbSerialLineControl {
  Future<void> setDtr(bool value);

  Future<void> setRts(bool value);
}
