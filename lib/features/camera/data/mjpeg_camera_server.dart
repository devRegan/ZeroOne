import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

final class MjpegCameraServer {
  MjpegCameraServer({
    required this._latestFrame,
    required this._framesPerSecond,
    required this._onClientCountChanged,
    required this._onBytesSent,
  });

  final Uint8List? Function() _latestFrame;
  final int Function() _framesPerSecond;
  final void Function(int count) _onClientCountChanged;
  final void Function(int bytes) _onBytesSent;
  HttpServer? _server;
  bool _running = false;
  int _clientCount = 0;

  bool get isRunning => _running;
  int get port => _server?.port ?? 0;

  Future<void> start(int port) async {
    if (_running) {
      throw StateError('The camera HTTP server is already running.');
    }
    if (port < 1024 || port > 65535) {
      throw RangeError.range(port, 1024, 65535, 'port');
    }
    final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    _server = server;
    _running = true;
    server.listen(
      (request) => unawaited(_handleRequest(request)),
      onError: (Object error, StackTrace stackTrace) {
        if (_running) Zone.current.handleUncaughtError(error, stackTrace);
      },
    );
  }

  Future<void> stop() async {
    _running = false;
    final server = _server;
    _server = null;
    if (server != null) await server.close(force: true);
    _clientCount = 0;
    _onClientCountChanged(0);
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final response = request.response;
    try {
      switch (request.uri.path) {
        case '/stream':
          await _stream(request);
        case '/snapshot':
          final frame = _latestFrame();
          if (frame == null) {
            response.statusCode = HttpStatus.serviceUnavailable;
            response.write('Camera frame is not ready.');
          } else {
            response.headers.contentType = ContentType('image', 'jpeg');
            response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
            response.add(frame);
            _onBytesSent(frame.length);
          }
          await response.close();
        case '/health':
          response.headers.contentType = ContentType.json;
          response.write('{"streaming":$_running,"clients":$_clientCount}');
          await response.close();
        default:
          response.statusCode = HttpStatus.notFound;
          response.write('Available endpoints: /stream, /snapshot, /health');
          await response.close();
      }
    } on SocketException {
      unawaited(response.close());
    } on HttpException {
      unawaited(response.close());
    } catch (error, stackTrace) {
      if (_running) Zone.current.handleUncaughtError(error, stackTrace);
      unawaited(response.close());
    }
  }

  Future<void> _stream(HttpRequest request) async {
    final response = request.response;
    response.headers
      ..set(
        HttpHeaders.contentTypeHeader,
        'multipart/x-mixed-replace; boundary=frame',
      )
      ..set(
        HttpHeaders.cacheControlHeader,
        'no-store, no-cache, must-revalidate',
      )
      ..set(HttpHeaders.connectionHeader, 'close');
    _clientCount++;
    _onClientCountChanged(_clientCount);
    try {
      await response.addStream(_frames());
      await response.close();
    } on SocketException {
      unawaited(response.close());
    } finally {
      _clientCount = (_clientCount - 1).clamp(0, 100000);
      _onClientCountChanged(_clientCount);
    }
  }

  Stream<List<int>> _frames() async* {
    while (_running) {
      final frame = _latestFrame();
      if (frame != null) {
        final header = ascii.encode(
          '--frame\r\n'
          'Content-Type: image/jpeg\r\n'
          'Content-Length: ${frame.length}\r\n\r\n',
        );
        _onBytesSent(header.length + frame.length + 2);
        yield header;
        yield frame;
        yield const [13, 10];
      }
      await Future<void>.delayed(
        Duration(milliseconds: (1000 / _framesPerSecond()).round()),
      );
    }
  }
}
