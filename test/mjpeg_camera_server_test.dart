import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/camera/data/mjpeg_camera_server.dart';

void main() {
  test('serves the latest JPEG snapshot and health status', () async {
    final portProbe = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = portProbe.port;
    await portProbe.close();
    final frame = Uint8List.fromList([0xff, 0xd8, 0x11, 0x22, 0xff, 0xd9]);
    var clients = 0;
    final streamConnected = Completer<void>();
    final server = MjpegCameraServer(
      latestFrame: () => frame,
      framesPerSecond: () => 10,
      onClientCountChanged: (value) {
        clients = value;
        if (value == 1 && !streamConnected.isCompleted) {
          streamConnected.complete();
        }
      },
      onBytesSent: (_) {},
    );
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.stop();
    });

    await server.start(port);
    final snapshot = await (await client.getUrl(
      Uri.parse('http://127.0.0.1:$port/snapshot'),
    )).close();
    expect(snapshot.statusCode, HttpStatus.ok);
    expect(snapshot.headers.contentType?.mimeType, 'image/jpeg');
    expect(
      await snapshot.fold<List<int>>([], (bytes, part) => bytes..addAll(part)),
      frame,
    );

    final health = await (await client.getUrl(
      Uri.parse('http://127.0.0.1:$port/health'),
    )).close();
    expect(health.statusCode, HttpStatus.ok);
    expect(
      await health.transform(const SystemEncoding().decoder).join(),
      contains('"streaming":true'),
    );

    final streamResponse = await (await client.getUrl(
      Uri.parse('http://127.0.0.1:$port/stream'),
    )).close();
    expect(streamResponse.statusCode, HttpStatus.ok);
    expect(
      streamResponse.headers.value(HttpHeaders.contentTypeHeader),
      contains('multipart/x-mixed-replace'),
    );
    await streamConnected.future.timeout(const Duration(seconds: 2));
    final stream = StreamIterator(streamResponse);
    expect(await stream.moveNext(), isTrue);
    expect(utf8.decode(stream.current), contains('--frame'));
    await stream.cancel();
    client.close(force: true);
    await server.stop();
    expect(clients, 0);
  });
}
