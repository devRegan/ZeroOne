import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/camera/data/camera_frame_pusher.dart';
import 'package:maker_hub/features/camera/domain/camera_stream_settings.dart';

void main() {
  test(
    'HTTP push posts one JPEG frame and validates the receiver response',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final requestHandled = Completer<void>();
      server.listen((request) async {
        expect(request.method, 'POST');
        expect(request.headers.contentType?.mimeType, 'image/jpeg');
        await request.drain<void>();
        request.response.statusCode = HttpStatus.noContent;
        await request.response.close();
        requestHandled.complete();
      });
      final pusher = CameraFramePusher(
        CameraPushTransport.httpPost,
        Uri.parse('http://127.0.0.1:${server.port}/frames'),
      );
      addTearDown(() async {
        await pusher.close();
        await server.close();
      });

      await pusher.connect();
      await pusher.sendFrame(Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]));
      await requestHandled.future;
    },
  );

  test('TCP push prefixes each JPEG with its big-endian byte length', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final acceptedSocket = server.first;
    final pusher = CameraFramePusher(
      CameraPushTransport.tcp,
      Uri.parse('tcp://127.0.0.1:${server.port}'),
    );
    addTearDown(() async {
      await pusher.close();
      await server.close();
    });

    await pusher.connect();
    final socket = await acceptedSocket;
    final frameReceived = Completer<Uint8List>();
    final received = <int>[];
    socket.listen((bytes) {
      received.addAll(bytes);
      if (received.length >= 8 && !frameReceived.isCompleted) {
        final length = ByteData.sublistView(Uint8List.fromList(received))
            .getUint32(0, Endian.big);
        if (received.length >= length + 4) {
          frameReceived.complete(
            Uint8List.fromList(received.sublist(4, length + 4)),
          );
        }
      }
    });
    final expected = Uint8List.fromList([0xff, 0xd8, 0x11, 0x22, 0xff, 0xd9]);
    await pusher.sendFrame(expected);

    expect(await frameReceived.future, expected);
    await socket.close();
  });

  test('WebSocket push sends each frame as a binary message', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final receivedFrame = Completer<Uint8List>();
    server.listen((request) async {
      final socket = await WebSocketTransformer.upgrade(request);
      await for (final message in socket) {
        if (message is List<int> && !receivedFrame.isCompleted) {
          receivedFrame.complete(Uint8List.fromList(message));
        }
      }
    });
    final pusher = CameraFramePusher(
      CameraPushTransport.webSocket,
      Uri.parse('ws://127.0.0.1:${server.port}/frames'),
    );
    addTearDown(() async {
      await pusher.close();
      await server.close(force: true);
    });

    await pusher.connect();
    final expected = Uint8List.fromList([0xff, 0xd8, 0xaa, 0xbb, 0xff, 0xd9]);
    await pusher.sendFrame(expected);

    expect(await receivedFrame.future, expected);
  });

  test('rejects mismatched endpoint schemes', () async {
    final pusher = CameraFramePusher(
      CameraPushTransport.webSocket,
      Uri.parse('http://127.0.0.1:8080'),
    );
    addTearDown(pusher.close);

    await expectLater(pusher.connect(), throwsFormatException);
  });
}
