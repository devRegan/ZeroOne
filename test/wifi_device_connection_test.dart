import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/connections/data/wifi_device_connection_factory.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';

void main() {
  test('TCP sends data and emits line-buffered responses', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final serverSubscription = server.listen((client) {
      client.listen(client.add);
    });
    final connection = TcpDeviceConnection(
      ConnectionProfile(
        type: ConnectionType.wifiTcp,
        address: '127.0.0.1',
        port: server.port,
      ),
    );
    final reply = Completer<String>();
    final incomingSubscription = connection.incoming.listen(
      (data) => reply.complete(utf8.decode(data)),
    );

    await connection.connect();
    await connection.send(Uint8List.fromList(utf8.encode('ping\n')));

    expect(await reply.future.timeout(const Duration(seconds: 2)), 'ping');

    await connection.disconnect();
    await incomingSubscription.cancel();
    await serverSubscription.cancel();
    await server.close();
  });

  test('UDP sends a datagram and receives the reply', () async {
    final server = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    final serverSubscription = server.listen((event) {
      if (event != RawSocketEvent.read) {
        return;
      }
      final datagram = server.receive();
      if (datagram != null) {
        server.send(
          Uint8List.fromList(utf8.encode('echo')),
          datagram.address,
          datagram.port,
        );
      }
    });
    final connection = UdpDeviceConnection(
      ConnectionProfile(
        type: ConnectionType.wifiUdp,
        address: '127.0.0.1',
        port: server.port,
      ),
    );
    final reply = Completer<String>();
    final incomingSubscription = connection.incoming.listen(
      (data) => reply.complete(utf8.decode(data)),
    );

    await connection.connect();
    await connection.send(Uint8List.fromList(utf8.encode('ping')));

    expect(await reply.future.timeout(const Duration(seconds: 2)), 'echo');

    await connection.disconnect();
    await incomingSubscription.cancel();
    await serverSubscription.cancel();
    server.close();
  });

  test('WebSocket sends and receives frames', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final serverSubscription = server.listen((request) async {
      final socket = await WebSocketTransformer.upgrade(request);
      socket.listen((message) {
        if (message is List<int>) {
          socket.add(message);
        } else {
          socket.add('echo:$message');
        }
      });
    });
    final connection = WebSocketDeviceConnection(
      ConnectionProfile(
        type: ConnectionType.webSocket,
        address: 'ws://127.0.0.1:${server.port}/',
      ),
    );
    final reply = Completer<String>();
    final incomingSubscription = connection.incoming.listen(
      (data) => reply.complete(utf8.decode(data)),
    );

    await connection.connect();
    await connection.send(Uint8List.fromList(utf8.encode('ping')));

    expect(await reply.future.timeout(const Duration(seconds: 2)), 'ping');

    await connection.disconnect();
    await incomingSubscription.cancel();
    await serverSubscription.cancel();
    await server.close(force: true);
  });

  test('HTTP POST sends a request and emits the response body', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final serverSubscription = server.listen((request) async {
      final body = await request
          .cast<List<int>>()
          .transform(utf8.decoder)
          .join();
      request.response
        ..write('echo:$body')
        ..close();
    });
    final connection = HttpDeviceConnection(
      ConnectionProfile(
        type: ConnectionType.http,
        address: 'http://127.0.0.1:${server.port}/',
        httpMethod: 'POST',
      ),
    );
    final replies = <String>[];
    final responseReceived = Completer<void>();
    final incomingSubscription = connection.incoming.listen((data) {
      final value = utf8.decode(data);
      replies.add(value);
      if (value == 'echo:ping') {
        responseReceived.complete();
      }
    });

    await connection.connect();
    await connection.send(Uint8List.fromList(utf8.encode('ping')));

    await responseReceived.future.timeout(const Duration(seconds: 2));
    expect(replies, contains('echo:ping'));

    await connection.disconnect();
    await incomingSubscription.cancel();
    await serverSubscription.cancel();
    await server.close(force: true);
  });

  test('HTTP GET sends manual text as a query parameter', () async {
    final requestReceived = Completer<String>();
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final serverSubscription = server.listen((request) {
      final message = request.uri.queryParameters['message'] ?? '';
      if (message.isNotEmpty) {
        requestReceived.complete(message);
      }
      request.response
        ..write('ok')
        ..close();
    });
    final connection = HttpDeviceConnection(
      ConnectionProfile(
        type: ConnectionType.http,
        address: 'http://127.0.0.1:${server.port}/',
      ),
    );

    await connection.connect();
    await connection.send(Uint8List.fromList(utf8.encode('hello world')));

    expect(
      await requestReceived.future.timeout(const Duration(seconds: 2)),
      'hello world',
    );

    await connection.disconnect();
    await serverSubscription.cancel();
    await server.close(force: true);
  });

  test('HTTP polling uses the configured path and interval', () async {
    var pollCount = 0;
    final secondPollReceived = Completer<void>();
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final serverSubscription = server.listen((request) {
      if (request.uri.path == '/state') {
        pollCount++;
        if (pollCount >= 2) {
          secondPollReceived.complete();
        }
        request.response
          ..write('state-$pollCount')
          ..close();
      } else {
        request.response
          ..statusCode = HttpStatus.notFound
          ..close();
      }
    });
    final connection = HttpDeviceConnection(
      ConnectionProfile(
        type: ConnectionType.http,
        address: 'http://127.0.0.1:${server.port}/',
        httpPollPath: '/state',
        pollIntervalSeconds: 1,
      ),
    );

    await connection.connect();
    await secondPollReceived.future.timeout(const Duration(seconds: 3));
    expect(pollCount, greaterThanOrEqualTo(2));

    await connection.disconnect();
    await serverSubscription.cancel();
    await server.close(force: true);
  });
}
