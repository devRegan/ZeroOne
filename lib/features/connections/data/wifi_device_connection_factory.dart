import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:typed_data/typed_data.dart';
import 'package:uuid/uuid.dart';

import '../../../core/logging/app_logger.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../domain/device_connection.dart';
import '../domain/device_connection_factory.dart';
import 'line_buffered_reader.dart';
import 'wifi_device_discovery.dart';

final class WifiDeviceConnectionFactory implements DeviceConnectionFactory {
  const WifiDeviceConnectionFactory();

  @override
  DeviceConnection create(ConnectionProfile profile) => switch (profile.type) {
    ConnectionType.wifiTcp => TcpDeviceConnection(profile),
    ConnectionType.wifiUdp => UdpDeviceConnection(profile),
    ConnectionType.webSocket => WebSocketDeviceConnection(profile),
    ConnectionType.http => HttpDeviceConnection(profile),
    ConnectionType.mqtt => MqttDeviceConnection(profile),
    _ => throw UnsupportedError(
      'The ${profile.type.label} Wi-Fi transport is not available.',
    ),
  };
}

abstract base class _WifiDeviceConnection implements DeviceConnection {
  _WifiDeviceConnection(this.profile);

  final ConnectionProfile profile;
  final StreamController<Uint8List> _incoming =
      StreamController<Uint8List>.broadcast(sync: true);
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast(sync: true);
  bool connected = false;
  bool disposed = false;

  @override
  Stream<Uint8List> get incoming => _incoming.stream;

  @override
  Stream<ConnectionState> get state => _state.stream;

  @override
  Future<void> disconnect();

  void emitState(ConnectionState value) {
    if (!_state.isClosed) {
      _state.add(value);
    }
  }

  void emitData(Uint8List value) {
    if (!_incoming.isClosed) {
      _incoming.add(value);
    }
  }

  void emitError(Object error, StackTrace stackTrace) {
    if (!_incoming.isClosed) {
      _incoming.addError(error, stackTrace);
    }
  }

  Future<void> finish(
    ConnectionState terminalState, {
    LineBufferedReader? lineReader,
  }) async {
    if (disposed) {
      return;
    }
    connected = false;
    final remainder = lineReader?.finish();
    if (remainder != null) {
      emitData(remainder);
    }
    emitState(terminalState);
    disposed = true;
    await _incoming.close();
    await _state.close();
  }

  String requireHost() {
    final host = profile.address?.trim().isNotEmpty == true
        ? profile.address!.trim()
        : profile.deviceId?.trim();
    if (host == null || host.isEmpty) {
      throw StateError('Enter an IP address or hostname for this device.');
    }
    return host;
  }

  int requirePort({required int defaultPort}) {
    final value = profile.port ?? defaultPort;
    if (value < 1 || value > 65535) {
      throw StateError('Port must be between 1 and 65535.');
    }
    return value;
  }

  void ensureCanConnect() {
    if (disposed) {
      throw StateError('This connection has been disposed.');
    }
  }

  StateError connectionError(String protocol, String host, Object error) =>
      StateError('$protocol "$host" failed: $error');
}

final class TcpDeviceConnection extends _WifiDeviceConnection {
  TcpDeviceConnection(super.profile);

  static const _connectTimeout = Duration(seconds: 8);

  final LineBufferedReader _lineReader = LineBufferedReader();
  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;

  @override
  ConnectionType get type => ConnectionType.wifiTcp;

  @override
  Future<void> connect() async {
    ensureCanConnect();
    final host = requireHost();
    final port = requirePort(defaultPort: 3333);
    emitState(ConnectionState.connecting);
    try {
      final socket = await Socket.connect(
        await WifiDeviceDiscovery.resolveHost(host),
        port,
        timeout: _connectTimeout,
      );
      _socket = socket;
      socket.setOption(SocketOption.tcpNoDelay, true);
      connected = true;
      emitState(ConnectionState.connected);
      _subscription = socket.listen(
        _receive,
        onError: (Object error, StackTrace stackTrace) {
          appLogger.e(
            'TCP receive failed.',
            error: error,
            stackTrace: stackTrace,
          );
          emitError(error, stackTrace);
          unawaited(finish(ConnectionState.error, lineReader: _lineReader));
        },
        onDone: () => unawaited(
          finish(ConnectionState.disconnected, lineReader: _lineReader),
        ),
        cancelOnError: true,
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'TCP connection failed.',
        error: error,
        stackTrace: stackTrace,
      );
      await finish(ConnectionState.error, lineReader: _lineReader);
      Error.throwWithStackTrace(
        connectionError('TCP', host, error),
        stackTrace,
      );
    }
  }

  void _receive(Uint8List data) {
    try {
      for (final line in _lineReader.add(data)) {
        emitData(line);
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'TCP line receive failed.',
        error: error,
        stackTrace: stackTrace,
      );
      unawaited(finish(ConnectionState.error, lineReader: _lineReader));
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    final socket = _socket;
    if (!connected || disposed || socket == null) {
      throw StateError('TCP device is not connected.');
    }
    try {
      socket.add(data);
      await socket.flush().timeout(_connectTimeout);
    } catch (error, stackTrace) {
      appLogger.e('TCP send failed.', error: error, stackTrace: stackTrace);
      await finish(ConnectionState.error, lineReader: _lineReader);
      throw connectionError('TCP send', requireHost(), error);
    }
  }

  @override
  Future<void> disconnect() async {
    if (disposed) {
      return;
    }
    emitState(ConnectionState.disconnecting);
    await _subscription?.cancel();
    _subscription = null;
    final socket = _socket;
    _socket = null;
    try {
      await socket?.close().timeout(const Duration(seconds: 2));
    } on TimeoutException {
      socket?.destroy();
    } finally {
      await finish(ConnectionState.disconnected, lineReader: _lineReader);
    }
  }
}

final class UdpDeviceConnection extends _WifiDeviceConnection {
  UdpDeviceConnection(super.profile);

  static const _resolveTimeout = Duration(seconds: 5);

  RawDatagramSocket? _socket;
  StreamSubscription<RawSocketEvent>? _subscription;
  InternetAddress? _remoteAddress;
  int? _remotePort;

  @override
  ConnectionType get type => ConnectionType.wifiUdp;

  @override
  Future<void> connect() async {
    ensureCanConnect();
    final host = requireHost();
    final port = requirePort(defaultPort: 3334);
    final localPort = profile.localPort ?? 0;
    if (localPort < 0 || localPort > 65535) {
      throw StateError('UDP listen port must be between 0 and 65535.');
    }
    emitState(ConnectionState.connecting);
    try {
      _remoteAddress = await WifiDeviceDiscovery.resolveHost(host)
          .timeout(_resolveTimeout);
      _remotePort = port;
      final socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        localPort,
        reuseAddress: true,
      ).timeout(_resolveTimeout);
      _socket = socket;
      _subscription = socket.listen(
        (event) {
          if (event != RawSocketEvent.read) {
            return;
          }
          Datagram? datagram;
          while ((datagram = socket.receive()) != null) {
            emitData(Uint8List.fromList(datagram!.data));
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          appLogger.e(
            'UDP receive failed.',
            error: error,
            stackTrace: stackTrace,
          );
          emitError(error, stackTrace);
          unawaited(finish(ConnectionState.error));
        },
        cancelOnError: true,
      );
      connected = true;
      emitState(ConnectionState.connected);
    } catch (error, stackTrace) {
      appLogger.e('UDP setup failed.', error: error, stackTrace: stackTrace);
      await finish(ConnectionState.error);
      Error.throwWithStackTrace(
        connectionError('UDP', host, error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    final socket = _socket;
    final address = _remoteAddress;
    final port = _remotePort;
    if (!connected ||
        disposed ||
        socket == null ||
        address == null ||
        port == null) {
      throw StateError('UDP device is not connected.');
    }
    try {
      final sent = socket.send(data, address, port);
      if (sent != data.length) {
        throw SocketException('UDP sent $sent of ${data.length} bytes.');
      }
    } catch (error, stackTrace) {
      appLogger.e('UDP send failed.', error: error, stackTrace: stackTrace);
      await finish(ConnectionState.error);
      throw connectionError('UDP send', requireHost(), error);
    }
  }

  @override
  Future<void> disconnect() async {
    if (disposed) {
      return;
    }
    emitState(ConnectionState.disconnecting);
    await _subscription?.cancel();
    _subscription = null;
    _socket?.close();
    _socket = null;
    await finish(ConnectionState.disconnected);
  }
}

final class WebSocketDeviceConnection extends _WifiDeviceConnection {
  WebSocketDeviceConnection(super.profile);

  static const _connectTimeout = Duration(seconds: 8);

  WebSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  String? _url;

  @override
  ConnectionType get type => ConnectionType.webSocket;

  @override
  Future<void> connect() async {
    ensureCanConnect();
    final host = requireHost();
    final uri = _webSocketUri(profile, host);
    emitState(ConnectionState.connecting);
    try {
      final address = await WifiDeviceDiscovery.resolveHost(uri.host);
      final resolvedUri = uri.replace(host: address.address);
      _url = resolvedUri.toString();
      final socket = await WebSocket.connect(_url!).timeout(_connectTimeout);
      _socket = socket;
      connected = true;
      emitState(ConnectionState.connected);
      _subscription = socket.listen(
        (message) {
          if (message is String) {
            emitData(Uint8List.fromList(utf8.encode(message)));
          } else if (message is List<int>) {
            emitData(Uint8List.fromList(message));
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          appLogger.e(
            'WebSocket receive failed.',
            error: error,
            stackTrace: stackTrace,
          );
          emitError(error, stackTrace);
          unawaited(finish(ConnectionState.error));
        },
        onDone: () => unawaited(finish(ConnectionState.disconnected)),
        cancelOnError: true,
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'WebSocket connection failed.',
        error: error,
        stackTrace: stackTrace,
      );
      await finish(ConnectionState.error);
      Error.throwWithStackTrace(
        connectionError('WebSocket', uri.host, error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    final socket = _socket;
    if (!connected || disposed || socket == null) {
      throw StateError('WebSocket is not connected.');
    }
    try {
      socket.add(data);
    } catch (error, stackTrace) {
      appLogger.e(
        'WebSocket send failed.',
        error: error,
        stackTrace: stackTrace,
      );
      await finish(ConnectionState.error);
      throw connectionError('WebSocket send', _url ?? 'device', error);
    }
  }

  @override
  Future<void> disconnect() async {
    if (disposed) {
      return;
    }
    emitState(ConnectionState.disconnecting);
    await _subscription?.cancel();
    _subscription = null;
    try {
      await _socket
          ?.close(WebSocketStatus.normalClosure)
          .timeout(const Duration(seconds: 2));
    } on TimeoutException {
      _socket?.close();
    } finally {
      _socket = null;
      await finish(ConnectionState.disconnected);
    }
  }
}

final class HttpDeviceConnection extends _WifiDeviceConnection {
  HttpDeviceConnection(super.profile);

  static const _requestTimeout = Duration(seconds: 8);

  final HttpClient _client = HttpClient()..connectionTimeout = _requestTimeout;
  Timer? _pollTimer;
  Future<void>? _pollFuture;
  bool _pollInProgress = false;
  Uri? _endpointUri;

  @override
  ConnectionType get type => ConnectionType.http;

  @override
  Future<void> connect() async {
    ensureCanConnect();
    final host = requireHost();
    final uri = _httpUri(profile, host);
    emitState(ConnectionState.connecting);
    try {
      final address = await WifiDeviceDiscovery.resolveHost(uri.host);
      _endpointUri = uri.replace(host: address.address);
      final method = _httpMethod(profile.httpMethod);
      final response = await _request(method, _pollUri(_endpointUri!), null);
      if (response.isNotEmpty) {
        emitData(response);
      }
      connected = true;
      emitState(ConnectionState.connected);
      if (profile.pollIntervalSeconds > 0) {
        _pollTimer = Timer.periodic(
          Duration(seconds: profile.pollIntervalSeconds),
          (_) {
            if (_pollInProgress) {
              return;
            }
            final poll = _poll();
            _pollFuture = poll;
            unawaited(poll);
          },
        );
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'HTTP connection failed.',
        error: error,
        stackTrace: stackTrace,
      );
      _client.close(force: true);
      await finish(ConnectionState.error);
      Error.throwWithStackTrace(
        connectionError('HTTP', uri.host, error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    if (!connected || disposed) {
      throw StateError('HTTP endpoint is not connected.');
    }
    final uri = _endpointUri ?? _httpUri(profile, requireHost());
    final method = _httpMethod(profile.httpMethod);
    final requestUri = method == 'GET'
        ? uri.replace(
            queryParameters: {
              ...uri.queryParameters,
              'message': utf8.decode(data, allowMalformed: true),
            },
          )
        : uri;
    try {
      final response = await _request(
        method,
        requestUri,
        method == 'GET' ? null : data,
      );
      if (response.isNotEmpty) {
        emitData(response);
      }
    } catch (error, stackTrace) {
      appLogger.e('HTTP request failed.', error: error, stackTrace: stackTrace);
      emitState(ConnectionState.error);
      Error.throwWithStackTrace(
        connectionError('HTTP request', uri.host, error),
        stackTrace,
      );
    }
  }

  Future<void> _poll() async {
    if (!connected || disposed || _pollInProgress) {
      return;
    }
    _pollInProgress = true;
    try {
      final response = await _request(
        _httpMethod(profile.httpMethod),
        _pollUri(_endpointUri ?? _httpUri(profile, requireHost())),
        null,
      );
      if (response.isNotEmpty) {
        emitData(response);
      }
    } catch (error, stackTrace) {
      appLogger.e('HTTP polling failed.', error: error, stackTrace: stackTrace);
      emitError(error, stackTrace);
      emitState(ConnectionState.error);
    } finally {
      _pollInProgress = false;
    }
  }

  Future<Uint8List> _request(String method, Uri uri, Uint8List? body) async {
    final request = await _client.openUrl(method, uri).timeout(_requestTimeout);
    request.headers.set(
      HttpHeaders.acceptHeader,
      'text/plain, application/json, */*',
    );
    if (body != null) {
      request.headers.contentType = ContentType.text;
      request.add(body);
    }
    final response = await request.close().timeout(_requestTimeout);
    final bytes = await response
        .fold<BytesBuilder>(
          BytesBuilder(copy: false),
          (builder, chunk) => builder..add(chunk),
        )
        .then((builder) => builder.takeBytes())
        .timeout(_requestTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = utf8.decode(bytes, allowMalformed: true).trim();
      throw HttpException(
        'HTTP ${response.statusCode}${detail.isEmpty ? '' : ': $detail'}',
        uri: uri,
      );
    }
    return Uint8List.fromList(bytes);
  }

  Uri _pollUri(Uri baseUri) {
    final path = profile.httpPollPath?.trim();
    return path == null || path.isEmpty ? baseUri : baseUri.resolve(path);
  }

  @override
  Future<void> disconnect() async {
    if (disposed) {
      return;
    }
    emitState(ConnectionState.disconnecting);
    _pollTimer?.cancel();
    _pollTimer = null;
    await _pollFuture;
    _client.close(force: true);
    await finish(ConnectionState.disconnected);
  }
}

final class MqttDeviceConnection extends _WifiDeviceConnection {
  MqttDeviceConnection(super.profile);

  static const _connectTimeout = Duration(seconds: 8);

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _subscription;

  @override
  ConnectionType get type => ConnectionType.mqtt;

  @override
  Future<void> connect() async {
    ensureCanConnect();
    final host = requireHost();
    final port = requirePort(defaultPort: 1883);
    final publishTopic = profile.mqttPublishTopic?.trim();
    final subscribeTopic = profile.mqttSubscribeTopic?.trim();
    final qos = _mqttQos(profile.mqttQos);
    if ((publishTopic == null || publishTopic.isEmpty) &&
        (subscribeTopic == null || subscribeTopic.isEmpty)) {
      throw StateError('Enter at least one MQTT publish or subscribe topic.');
    }
    emitState(ConnectionState.connecting);
    final client =
        MqttServerClient.withPort(
            (await WifiDeviceDiscovery.resolveHost(host)).address,
            'zeroone-${const Uuid().v4()}',
            port,
            maxConnectionAttempts: 1,
          )
          ..connectionTimeout = _connectTimeout.inMilliseconds
          ..connectTimeoutPeriod = _connectTimeout.inMilliseconds
          ..keepAlivePeriod = 30
          ..onDisconnected = () {
            if (!disposed) {
              unawaited(finish(ConnectionState.disconnected));
            }
          };
    _client = client;
    try {
      final username = profile.credentials['username'];
      final password = profile.credentials['password'];
      final status = await client
          .connect(
            username?.isEmpty == true ? null : username,
            password?.isEmpty == true ? null : password,
          )
          .timeout(_connectTimeout);
      if (status?.state != MqttConnectionState.connected) {
        throw StateError(
          'Broker refused the connection${status?.returnCode == null ? '' : ' (${status!.returnCode})'}.',
        );
      }
      _subscription = client.updates?.listen(
        (messages) {
          for (final message in messages) {
            final payload = message.payload;
            if (payload is MqttPublishMessage) {
              emitData(Uint8List.fromList(payload.payload.message));
            }
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          appLogger.e(
            'MQTT receive failed.',
            error: error,
            stackTrace: stackTrace,
          );
          emitError(error, stackTrace);
          unawaited(finish(ConnectionState.error));
        },
      );
      if (subscribeTopic != null && subscribeTopic.isNotEmpty) {
        client.subscribe(subscribeTopic, qos);
      }
      connected = true;
      emitState(ConnectionState.connected);
    } catch (error, stackTrace) {
      appLogger.e(
        'MQTT connection failed.',
        error: error,
        stackTrace: stackTrace,
      );
      await _subscription?.cancel();
      _subscription = null;
      client.disconnect();
      await finish(ConnectionState.error);
      Error.throwWithStackTrace(
        connectionError('MQTT', host, error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    if (!connected || disposed) {
      throw StateError('MQTT broker is not connected.');
    }
    final topic = profile.mqttPublishTopic?.trim();
    if (topic == null || topic.isEmpty) {
      throw StateError('Set an MQTT publish topic before sending.');
    }
    final client = _client;
    if (client == null) {
      throw StateError('MQTT broker is not connected.');
    }
    try {
      final payload = Uint8Buffer()..addAll(data);
      client.publishMessage(topic, _mqttQos(profile.mqttQos), payload);
    } catch (error, stackTrace) {
      appLogger.e('MQTT publish failed.', error: error, stackTrace: stackTrace);
      emitState(ConnectionState.error);
      Error.throwWithStackTrace(
        connectionError('MQTT publish', topic, error),
        stackTrace,
      );
    }
  }

  @override
  Future<void> disconnect() async {
    if (disposed) {
      return;
    }
    emitState(ConnectionState.disconnecting);
    await _subscription?.cancel();
    _subscription = null;
    _client?.disconnect();
    _client = null;
    await finish(ConnectionState.disconnected);
  }
}

MqttQos _mqttQos(int value) => switch (value) {
  0 => MqttQos.atMostOnce,
  1 => MqttQos.atLeastOnce,
  2 => MqttQos.exactlyOnce,
  _ => throw StateError('MQTT QoS must be 0, 1, or 2.'),
};

String _httpMethod(String method) {
  final normalized = method.trim().toUpperCase();
  if (normalized != 'GET' && normalized != 'POST') {
    throw StateError('HTTP method must be GET or POST.');
  }
  return normalized;
}

Uri _httpUri(ConnectionProfile profile, String host) {
  final hasScheme = host.contains('://');
  final uri = Uri.parse(hasScheme ? host : 'http://$host');
  if (uri.host.isEmpty || (uri.scheme != 'http' && uri.scheme != 'https')) {
    throw FormatException('Enter an HTTP or HTTPS URL, or a hostname.');
  }
  if (!uri.hasPort && profile.port != null) {
    return uri.replace(port: profile.port);
  }
  return uri;
}

Uri _webSocketUri(ConnectionProfile profile, String host) {
  final hasScheme = host.contains('://');
  final uri = Uri.parse(hasScheme ? host : 'ws://$host');
  if (uri.host.isEmpty || (uri.scheme != 'ws' && uri.scheme != 'wss')) {
    throw FormatException('Enter a WebSocket URL (ws:// or wss://).');
  }
  if (!uri.hasPort) {
    final defaultPort = uri.scheme == 'wss' ? 443 : 81;
    return uri.replace(port: profile.port ?? defaultPort);
  }
  return uri;
}
