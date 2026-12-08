import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart' as ble;

import '../../../app/providers/app_settings_provider.dart';
import '../../../core/logging/app_logger.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../protocol/data/protocol_processor.dart';
import '../../protocol/domain/parsed_data.dart';
import '../../protocol/domain/protocol_settings.dart';
import '../data/bluetooth_device_connection_factory.dart';
import '../data/classic_bluetooth_service.dart';
import '../data/connection_foreground_service.dart';
import '../data/connection_permission_service.dart';
import '../data/mock_connection.dart';
import '../data/project_device_connection_factory.dart';
import '../data/usb_serial_device_connection_factory.dart';
import '../data/usb_serial_gateway.dart';
import '../data/wifi_device_connection_factory.dart';
import '../domain/connection_status.dart';
import '../domain/device_connection.dart';
import '../domain/device_connection_factory.dart';
import '../domain/permission_purpose.dart';
import '../domain/reconnect_policy.dart';

final reactiveBleClientProvider = Provider<ble.FlutterReactiveBle>(
  (ref) => ble.FlutterReactiveBle(),
);

final classicBluetoothServiceProvider = Provider<ClassicBluetoothService>(
  (ref) => const ClassicBluetoothService(),
);

final usbSerialGatewayProvider = Provider<UsbSerialGateway>(
  (ref) => PluginUsbSerialGateway(),
);

final deviceConnectionFactoryProvider = Provider<DeviceConnectionFactory>(
  (ref) => ProjectDeviceConnectionFactory(
    bluetoothFactory: BluetoothDeviceConnectionFactory(
      bleClientProvider: () => ref.read(reactiveBleClientProvider),
      classicService: ref.watch(classicBluetoothServiceProvider),
    ),
    wifiFactory: const WifiDeviceConnectionFactory(),
    usbSerialFactory: UsbSerialDeviceConnectionFactory(
      gateway: ref.watch(usbSerialGatewayProvider),
    ),
  ),
);

final reconnectPolicyProvider = Provider<ReconnectPolicy>(
  (ref) => const ReconnectPolicy(),
);

final runtimePermissionGatewayProvider = Provider<RuntimePermissionGateway>(
  (ref) => const PermissionHandlerGateway(),
);

final androidApiLevelProvider = Provider<AndroidApiLevelProvider>(
  (ref) => const DeviceInfoAndroidApiLevelProvider(),
);

final connectionPermissionServiceProvider =
    Provider<ConnectionPermissionService>((ref) {
      return PermissionHandlerConnectionPermissionService(
        gateway: ref.watch(runtimePermissionGatewayProvider),
        androidApiLevelProvider: ref.watch(androidApiLevelProvider),
      );
    });

final connectionManagerProvider =
    NotifierProvider<ConnectionManager, Map<String, ProjectConnectionStatus>>(
      ConnectionManager.new,
    );

class ConnectionManager extends Notifier<Map<String, ProjectConnectionStatus>> {
  final Map<String, _ManagedConnection> _connections = {};
  final Map<String, List<Uint8List>> _stopCommands = {};
  late DeviceConnectionFactory _factory;
  late ReconnectPolicy _reconnectPolicy;
  StreamSubscription<void>? _serviceEventsSubscription;
  bool _foregroundServiceRunning = false;

  @override
  Map<String, ProjectConnectionStatus> build() {
    _factory = ref.watch(deviceConnectionFactoryProvider);
    _reconnectPolicy = ref.watch(reconnectPolicyProvider);
    ref.listen(appSettingsProvider, (previous, next) {
      _applySettings(switch (next) {
        AsyncData<AppSettings>(:final value) => value,
        _ => const AppSettings(),
      });
    });
    _serviceEventsSubscription = ConnectionForegroundService.disconnectRequests
        .listen(
          (_) => unawaited(_disconnectAllFromNotification()),
          onError: (Object error, StackTrace stackTrace) {
            appLogger.e(
              'Could not receive the connection notification action.',
              error: error,
              stackTrace: stackTrace,
            );
          },
        );
    ref.onDispose(() {
      unawaited(_serviceEventsSubscription?.cancel());
      unawaited(_disposeAll());
    });
    return const {};
  }

  Future<void> connect(
    String projectId,
    ConnectionProfile profile, {
    ProtocolSettings protocolSettings = const ProtocolSettings(),
  }) async {
    _validateProjectId(projectId);
    if (_connections.containsKey(projectId)) {
      await disconnect(projectId);
    }

    final settings = _settings;
    final effectiveProfile =
        profile.type == ConnectionType.usbSerial && profile.baudRate == null
        ? profile.copyWith(baudRate: settings.defaultBaudRate)
        : profile;
    late final DeviceConnection connection;
    try {
      connection = _factory.create(effectiveProfile);
    } catch (error, stackTrace) {
      _setStatus(
        projectId,
        ProjectConnectionStatus(
          state: ConnectionState.error,
          type: effectiveProfile.type,
          lastMessage: error.toString(),
        ),
      );
      Error.throwWithStackTrace(error, stackTrace);
    }

    final session = _ManagedConnection(
      projectId: projectId,
      profile: effectiveProfile,
      autoReconnect: profile.autoReconnect && settings.autoReconnect,
      connection: connection,
      protocolProcessor: ProtocolProcessor(protocolSettings),
    );
    _connections[projectId] = session;
    _setStatus(
      projectId,
      ProjectConnectionStatus(
        state: ConnectionState.connecting,
        type: effectiveProfile.type,
      ),
    );
    _listenToConnection(session);

    try {
      await connection.connect();
    } catch (error, stackTrace) {
      if (!_isCurrent(session) || session.manuallyDisconnected) {
        return;
      }
      _recordFailure(session, error, stackTrace);
      await _releaseAfterFailure(session);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> disconnect(String projectId) async {
    final wasConnected = state[projectId]?.state == ConnectionState.connected;
    final session = _connections[projectId];
    if (session == null) {
      final previous = state[projectId];
      _setStatus(
        projectId,
        ProjectConnectionStatus(
          state: ConnectionState.disconnected,
          type: previous?.type,
        ),
      );
      return;
    }

    session.manuallyDisconnected = true;
    session.reconnectTimer?.cancel();
    session.reconnectTimer = null;
    session.heartbeatTimer?.cancel();
    session.heartbeatTimer = null;
    _setStatus(
      projectId,
      ProjectConnectionStatus(
        state: ConnectionState.disconnecting,
        type: session.type,
      ),
    );
    Object? stopError;
    StackTrace? stopStackTrace;
    try {
      if (_settings.stopOnDisconnect && wasConnected) {
        try {
          await _sendFailsafeStop(session);
        } catch (error, stackTrace) {
          appLogger.e(
            'Could not send the configured stop command before disconnecting '
            'project "$projectId".',
            error: error,
            stackTrace: stackTrace,
          );
          stopError = error;
          stopStackTrace = stackTrace;
        }
      }
      _connections.remove(projectId);
      await _releaseConnection(session);
      await session.protocolProcessor.dispose();
      if (stopError != null) {
        Error.throwWithStackTrace(stopError, stopStackTrace!);
      }
      _setStatus(
        projectId,
        ProjectConnectionStatus(
          state: ConnectionState.disconnected,
          type: session.type,
        ),
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not disconnect project "$projectId".',
        error: error,
        stackTrace: stackTrace,
      );
      _setStatus(
        projectId,
        ProjectConnectionStatus(
          state: ConnectionState.error,
          type: session.type,
          lastMessage: error.toString(),
        ),
      );
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> disconnectAll() async {
    Object? firstError;
    StackTrace? firstStackTrace;
    for (final projectId in _connections.keys.toList(growable: false)) {
      try {
        await disconnect(projectId);
      } catch (error, stackTrace) {
        firstError ??= error;
        firstStackTrace ??= stackTrace;
      }
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }
  }

  void configureStopCommands(String projectId, Iterable<Uint8List> commands) {
    _validateProjectId(projectId);
    _stopCommands[projectId] = commands
        .where((command) => command.isNotEmpty)
        .map(Uint8List.fromList)
        .toList(growable: false);
  }

  Future<void> emergencyStop(String projectId) async {
    final session = _connections[projectId];
    if (session == null ||
        state[projectId]?.state != ConnectionState.connected) {
      throw StateError('Project "$projectId" is not connected.');
    }
    await _sendFailsafeStop(session);
  }

  Future<void> sendFailsafeStopAll() async {
    Object? firstError;
    StackTrace? firstStackTrace;
    for (final session in _connections.values.toList(growable: false)) {
      if (state[session.projectId]?.state != ConnectionState.connected) {
        continue;
      }
      try {
        await _sendFailsafeStop(session);
      } catch (error, stackTrace) {
        firstError ??= error;
        firstStackTrace ??= stackTrace;
      }
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }
  }

  Future<void> _disconnectAllFromNotification() async {
    try {
      await disconnectAll();
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not disconnect all hardware connections from the notification.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> send(String projectId, Uint8List data) async {
    final session = _connections[projectId];
    if (session == null ||
        state[projectId]?.state != ConnectionState.connected) {
      throw StateError('Project "$projectId" is not connected.');
    }
    await session.connection.send(data);
  }

  Stream<ParsedDataValue> watchParsedData(String projectId) {
    final session = _connections[projectId];
    if (session == null) {
      return const Stream<ParsedDataValue>.empty();
    }
    return session.protocolProcessor.stream;
  }

  Stream<Uint8List> watchRawData(String projectId) {
    final session = _connections[projectId];
    if (session == null) {
      return const Stream<Uint8List>.empty();
    }
    return session.protocolProcessor.bytesStream;
  }

  Future<void> setUsbSerialDtr(String projectId, bool value) async {
    final control = _usbSerialControl(projectId);
    await control.setDtr(value);
  }

  Future<void> setUsbSerialRts(String projectId, bool value) async {
    final control = _usbSerialControl(projectId);
    await control.setRts(value);
  }

  void simulateDrop(String projectId) {
    final session = _connections[projectId];
    if (session == null || session.connection is! MockConnection) {
      throw StateError('Project "$projectId" has no active mock connection.');
    }
    (session.connection as MockConnection).simulateDrop();
  }

  void _listenToConnection(_ManagedConnection session) {
    session.stateSubscription = session.connection.state.listen(
      (connectionState) => _onConnectionState(session, connectionState),
      onError: (Object error, StackTrace stackTrace) {
        _recordFailure(session, error, stackTrace);
      },
      onDone: () {
        if (!session.manuallyDisconnected) {
          _handleUnexpectedClose(session);
        }
      },
    );
    session.incomingSubscription = session.connection.incoming.listen(
      (bytes) {
        if (!_isCurrent(session)) {
          return;
        }
        session.protocolProcessor.add(bytes);
        final current = state[session.projectId];
        if (current == null) {
          return;
        }
        _setStatus(
          session.projectId,
          current.copyWith(
            lastMessage: utf8.decode(bytes, allowMalformed: true),
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        _recordFailure(session, error, stackTrace);
      },
    );
  }

  void _onConnectionState(
    _ManagedConnection session,
    ConnectionState connectionState,
  ) {
    if (!_isCurrent(session)) {
      return;
    }
    if (connectionState == ConnectionState.connected) {
      session.reconnectTimer?.cancel();
      session.reconnectTimer = null;
      session.reconnectAttempt = 0;
      session.isReconnecting = false;
      _setStatus(
        session.projectId,
        (state[session.projectId] ??
                ProjectConnectionStatus(type: session.type))
            .copyWith(
              state: ConnectionState.connected,
              type: session.type,
              reconnectAttempt: 0,
            ),
      );
      _startHeartbeat(session);
      return;
    }
    if (connectionState == ConnectionState.disconnected ||
        connectionState == ConnectionState.error) {
      session.heartbeatTimer?.cancel();
      session.heartbeatTimer = null;
      if (session.autoReconnect && !session.manuallyDisconnected) {
        _scheduleReconnect(session);
      } else {
        _setStatus(
          session.projectId,
          ProjectConnectionStatus(state: connectionState, type: session.type),
        );
      }
      return;
    }

    final displayedState =
        session.isReconnecting && connectionState == ConnectionState.connecting
        ? ConnectionState.reconnecting
        : connectionState;
    _setStatus(
      session.projectId,
      (state[session.projectId] ?? ProjectConnectionStatus(type: session.type))
          .copyWith(state: displayedState, type: session.type),
    );
  }

  void _scheduleReconnect(_ManagedConnection session, {String? message}) {
    if (!_isCurrent(session) ||
        !session.autoReconnect ||
        session.manuallyDisconnected ||
        session.reconnectTimer != null) {
      return;
    }
    session.isReconnecting = true;
    session.reconnectAttempt++;
    final delay = _reconnectPolicy.delayForAttempt(session.reconnectAttempt);
    final current =
        state[session.projectId] ?? ProjectConnectionStatus(type: session.type);
    _setStatus(
      session.projectId,
      current.copyWith(
        state: ConnectionState.reconnecting,
        type: session.type,
        reconnectAttempt: session.reconnectAttempt,
        lastMessage: message ?? current.lastMessage,
      ),
    );
    session.reconnectTimer = Timer(delay, () {
      session.reconnectTimer = null;
      unawaited(_reconnect(session));
    });
  }

  Future<void> _reconnect(_ManagedConnection session) async {
    if (!_isCurrent(session) || session.manuallyDisconnected) {
      return;
    }
    try {
      await _releaseConnection(session);
      session.heartbeatTimer?.cancel();
      session.heartbeatTimer = null;
      if (!_isCurrent(session) || session.manuallyDisconnected) {
        return;
      }
      session.connection = _factory.create(session.profile);
      _listenToConnection(session);
      await session.connection.connect();
    } catch (error, stackTrace) {
      _recordFailure(session, error, stackTrace);
      await _releaseAfterFailure(session);
    }
  }

  Future<void> _releaseAfterFailure(_ManagedConnection session) async {
    try {
      await _releaseConnection(session);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not clean up failed connection for project "${session.projectId}".',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _recordFailure(
    _ManagedConnection session,
    Object error,
    StackTrace stackTrace,
  ) {
    if (!_isCurrent(session)) {
      return;
    }
    appLogger.e(
      'Connection failed for project "${session.projectId}".',
      error: error,
      stackTrace: stackTrace,
    );
    final current =
        state[session.projectId] ?? ProjectConnectionStatus(type: session.type);
    _setStatus(
      session.projectId,
      current.copyWith(
        state: ConnectionState.error,
        type: session.type,
        lastMessage: error.toString(),
      ),
    );
    if (session.autoReconnect && !session.manuallyDisconnected) {
      _scheduleReconnect(session, message: error.toString());
    }
  }

  void _handleUnexpectedClose(_ManagedConnection session) {
    if (!_isCurrent(session)) {
      return;
    }
    if (session.autoReconnect) {
      _scheduleReconnect(session);
    } else {
      _setStatus(
        session.projectId,
        ProjectConnectionStatus(
          state: ConnectionState.disconnected,
          type: session.type,
        ),
      );
    }
  }

  Future<void> _releaseConnection(_ManagedConnection session) async {
    session.heartbeatTimer?.cancel();
    session.heartbeatTimer = null;
    await session.stateSubscription?.cancel();
    await session.incomingSubscription?.cancel();
    session.stateSubscription = null;
    session.incomingSubscription = null;
    await session.connection.disconnect();
  }

  Future<void> _disposeAll() async {
    final sessions = _connections.values.toList(growable: false);
    _connections.clear();
    for (final session in sessions) {
      session.manuallyDisconnected = true;
      session.reconnectTimer?.cancel();
      session.heartbeatTimer?.cancel();
      try {
        await _releaseConnection(session);
        await session.protocolProcessor.dispose();
      } catch (error, stackTrace) {
        appLogger.e(
          'Could not dispose connection for project "${session.projectId}".',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    _stopCommands.clear();
    try {
      await ConnectionForegroundService.stop();
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not stop the hardware connection foreground service.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  bool _isCurrent(_ManagedConnection session) =>
      identical(_connections[session.projectId], session);

  UsbSerialLineControl _usbSerialControl(String projectId) {
    final session = _connections[projectId];
    if (session == null) {
      throw StateError(
        'Project "$projectId" has no connected USB serial port.',
      );
    }
    final control = switch (session.connection) {
      UsbSerialLineControl usbControl => usbControl,
      _ => null,
    };
    if (state[projectId]?.state != ConnectionState.connected ||
        control == null) {
      throw StateError(
        'Project "$projectId" has no connected USB serial port.',
      );
    }
    return control;
  }

  void _setStatus(String projectId, ProjectConnectionStatus status) {
    state = Map.unmodifiable({...state, projectId: status});
    _syncForegroundService();
  }

  AppSettings get _settings => switch (ref.read(appSettingsProvider)) {
    AsyncData<AppSettings>(:final value) => value,
    _ => const AppSettings(),
  };

  void _applySettings(AppSettings settings) {
    for (final session in _connections.values) {
      session.autoReconnect =
          session.profile.autoReconnect && settings.autoReconnect;
      session.heartbeatTimer?.cancel();
      session.heartbeatTimer = null;
      if (settings.heartbeatEnabled &&
          state[session.projectId]?.state == ConnectionState.connected) {
        _startHeartbeat(session);
      }
    }
  }

  void _startHeartbeat(_ManagedConnection session) {
    session.heartbeatTimer?.cancel();
    session.heartbeatTimer = null;
    final settings = _settings;
    if (!settings.heartbeatEnabled ||
        settings.heartbeatPayload.isEmpty ||
        state[session.projectId]?.state != ConnectionState.connected) {
      return;
    }
    final payload = Uint8List.fromList(utf8.encode(settings.heartbeatPayload));
    session.heartbeatTimer = Timer.periodic(
      Duration(
        seconds: settings.heartbeatIntervalSeconds.clamp(1, 3600).toInt(),
      ),
      (_) async {
        if (!_isCurrent(session) ||
            state[session.projectId]?.state != ConnectionState.connected ||
            session.heartbeatInFlight) {
          return;
        }
        session.heartbeatInFlight = true;
        try {
          await session.connection.send(payload);
        } catch (error, stackTrace) {
          _recordFailure(session, error, stackTrace);
        } finally {
          session.heartbeatInFlight = false;
        }
      },
    );
  }

  Future<void> _sendFailsafeStop(_ManagedConnection session) async {
    final configured = _stopCommands[session.projectId];
    final commands = configured == null || configured.isEmpty
        ? [Uint8List.fromList(utf8.encode(_settings.stopCommand))]
        : configured;
    for (final command in commands) {
      if (command.isNotEmpty) {
        await session.connection
            .send(command)
            .timeout(const Duration(seconds: 2));
      }
    }
  }

  void _syncForegroundService() {
    final shouldRun = state.values.any(
      (status) =>
          status.state == ConnectionState.connected ||
          status.state == ConnectionState.connecting ||
          status.state == ConnectionState.reconnecting,
    );
    if (shouldRun == _foregroundServiceRunning) return;
    _foregroundServiceRunning = shouldRun;
    unawaited(_setForegroundServiceRunning(shouldRun));
  }

  Future<void> _setForegroundServiceRunning(bool running) async {
    try {
      if (running) {
        await ConnectionForegroundService.start();
      } else {
        await ConnectionForegroundService.stop();
      }
    } catch (error, stackTrace) {
      _foregroundServiceRunning = false;
      appLogger.e(
        running
            ? 'Could not start the hardware connection foreground service.'
            : 'Could not stop the hardware connection foreground service.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _validateProjectId(String projectId) {
    if (projectId.trim().isEmpty) {
      throw ArgumentError.value(projectId, 'projectId', 'Cannot be empty.');
    }
  }
}

class _ManagedConnection {
  _ManagedConnection({
    required this.projectId,
    required this.profile,
    required this.autoReconnect,
    required this.connection,
    required this.protocolProcessor,
  });

  final String projectId;
  final ConnectionProfile profile;
  ConnectionType get type => profile.type;
  bool autoReconnect;
  DeviceConnection connection;
  final ProtocolProcessor protocolProcessor;
  StreamSubscription<ConnectionState>? stateSubscription;
  StreamSubscription<Uint8List>? incomingSubscription;
  Timer? reconnectTimer;
  Timer? heartbeatTimer;
  int reconnectAttempt = 0;
  bool isReconnecting = false;
  bool manuallyDisconnected = false;
  bool heartbeatInFlight = false;
}
