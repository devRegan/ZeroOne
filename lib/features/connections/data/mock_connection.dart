import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../../projects/domain/models/connection_type.dart';
import '../domain/device_connection.dart';

class MockConnection implements DeviceConnection {
  MockConnection({
    this.connectionDelay = const Duration(milliseconds: 80),
    this.sensorInterval = const Duration(seconds: 1),
  });

  final Duration connectionDelay;
  final Duration sensorInterval;
  final StreamController<Uint8List> _incoming =
      StreamController<Uint8List>.broadcast(sync: true);
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast(sync: true);

  Timer? _sensorTimer;
  bool _connected = false;
  bool _disposed = false;
  int _sensorSequence = 0;

  @override
  ConnectionType get type => ConnectionType.mock;

  @override
  Stream<Uint8List> get incoming => _incoming.stream;

  @override
  Stream<ConnectionState> get state => _state.stream;

  @override
  Future<void> connect() async {
    _ensureNotDisposed();
    if (_connected) {
      return;
    }

    _emitState(ConnectionState.connecting);
    await Future<void>.delayed(connectionDelay);
    _ensureNotDisposed();
    _connected = true;
    _emitState(ConnectionState.connected);
    _sensorTimer = Timer.periodic(sensorInterval, (_) => _emitSensorReading());
  }

  @override
  Future<void> disconnect() async {
    if (_disposed) {
      return;
    }
    _emitState(ConnectionState.disconnecting);
    _sensorTimer?.cancel();
    _sensorTimer = null;
    _connected = false;
    _emitState(ConnectionState.disconnected);
    _disposed = true;
    await _incoming.close();
    await _state.close();
  }

  @override
  Future<void> send(Uint8List data) async {
    _ensureConnected();
    final message = utf8.decode(data, allowMalformed: true);
    _incoming.add(
      Uint8List.fromList(utf8.encode(jsonEncode({'echo': message}))),
    );
  }

  void simulateIncoming(Uint8List data) {
    _ensureConnected();
    _incoming.add(Uint8List.fromList(data));
  }

  void simulateDrop() {
    _ensureConnected();
    _sensorTimer?.cancel();
    _sensorTimer = null;
    _connected = false;
    _emitState(ConnectionState.disconnected);
  }

  void _emitSensorReading() {
    if (!_connected || _incoming.isClosed) {
      return;
    }
    _sensorSequence++;
    final temperature = 20 + (_sensorSequence % 8);
    _incoming.add(
      Uint8List.fromList(
        utf8.encode(
          '${jsonEncode({'sensor': 'temperature', 'value': temperature, 'unit': 'C'})}\n',
        ),
      ),
    );
  }

  void _emitState(ConnectionState value) {
    if (!_state.isClosed) {
      _state.add(value);
    }
  }

  void _ensureConnected() {
    _ensureNotDisposed();
    if (!_connected) {
      throw StateError('The mock connection is not connected.');
    }
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('The mock connection has been disposed.');
    }
  }
}
