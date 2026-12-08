import 'dart:io';
import 'dart:typed_data';

import '../domain/camera_stream_settings.dart';

final class CameraFramePusher {
  CameraFramePusher(this.transport, this.endpoint);

  final CameraPushTransport transport;
  final Uri endpoint;
  final HttpClient _httpClient = HttpClient()
    ..connectionTimeout = const Duration(seconds: 5);
  Socket? _tcpSocket;
  WebSocket? _webSocket;
  bool _disposed = false;

  Future<void> connect() async {
    if (_disposed) throw StateError('The frame pusher is closed.');
    switch (transport) {
      case CameraPushTransport.tcp:
        _requireScheme('tcp');
        _tcpSocket = await Socket.connect(
          endpoint.host,
          _requirePort(),
          timeout: const Duration(seconds: 5),
        );
      case CameraPushTransport.webSocket:
        if (endpoint.scheme != 'ws' && endpoint.scheme != 'wss') {
          throw const FormatException('Use a ws:// or wss:// WebSocket URL.');
        }
        _webSocket = await WebSocket.connect(endpoint.toString())
            .timeout(const Duration(seconds: 5));
      case CameraPushTransport.httpPost:
        if (endpoint.scheme != 'http' && endpoint.scheme != 'https') {
          throw const FormatException('Use an http:// or https:// URL.');
        }
        if (endpoint.host.isEmpty) {
          throw const FormatException('Enter an HTTP endpoint URL.');
        }
    }
  }

  Future<void> sendFrame(Uint8List jpeg) async {
    if (_disposed) throw StateError('The frame pusher is closed.');
    switch (transport) {
      case CameraPushTransport.tcp:
        final socket = _tcpSocket;
        if (socket == null) {
          throw StateError('TCP frame target is not connected.');
        }
        final length = ByteData(4)..setUint32(0, jpeg.length, Endian.big);
        socket
          ..add(length.buffer.asUint8List())
          ..add(jpeg);
        await socket.flush();
      case CameraPushTransport.webSocket:
        final socket = _webSocket;
        if (socket == null) {
          throw StateError('WebSocket frame target is not connected.');
        }
        socket.add(jpeg);
      case CameraPushTransport.httpPost:
        final request = await _httpClient.postUrl(endpoint);
        request.headers.contentType = ContentType('image', 'jpeg');
        request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
        request.add(jpeg);
        final response = await request.close().timeout(
          const Duration(seconds: 8),
        );
        await response.drain<void>().timeout(const Duration(seconds: 8));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw HttpException(
            'Image endpoint returned HTTP ${response.statusCode}.',
            uri: endpoint,
          );
        }
    }
  }

  Future<void> close() async {
    if (_disposed) return;
    _disposed = true;
    _tcpSocket?.destroy();
    _tcpSocket = null;
    await _webSocket?.close();
    _webSocket = null;
    _httpClient.close(force: true);
  }

  void _requireScheme(String scheme) {
    if (endpoint.scheme != scheme || endpoint.host.isEmpty) {
      throw const FormatException('Use a tcp://host:port endpoint.');
    }
    _requirePort();
  }

  int _requirePort() {
    final port = endpoint.hasPort ? endpoint.port : 0;
    if (port < 1 || port > 65535) {
      throw const FormatException('The TCP target needs a valid port.');
    }
    return port;
  }
}
