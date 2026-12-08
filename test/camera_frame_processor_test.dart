import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:maker_hub/features/camera/data/camera_frame_processor.dart';

void main() {
  test(
    'converts YUV420 to resized, rotated grayscale JPEG off-thread input',
    () {
      final job = cameraFrameJob(
        width: 2,
        height: 2,
        planes: [
          Uint8List.fromList([16, 80, 160, 235]),
          Uint8List.fromList([128]),
          Uint8List.fromList([128]),
        ],
        rowStrides: [2, 1, 1],
        pixelStrides: [1, 1, 1],
        outputWidth: 2,
        outputHeight: 2,
        rotationDegrees: 90,
        grayscale: true,
        flipHorizontal: true,
        jpegQuality: 80,
      );

      final jpeg = encodeYuv420Frame(job);
      final decoded = img.decodeJpg(jpeg);

      expect(decoded, isNotNull);
      expect(decoded!.width, 2);
      expect(decoded.height, 2);
      for (final pixel in decoded) {
        expect(pixel.r, closeTo(pixel.g, 3));
        expect(pixel.g, closeTo(pixel.b, 3));
      }
    },
  );

  test('rejects missing YUV planes instead of producing a fake frame', () {
    expect(
      () => encodeYuv420Frame({
        'width': 2,
        'height': 2,
        'planes': <Uint8List>[],
        'rowStrides': <int>[],
        'pixelStrides': <int>[],
        'outputWidth': 2,
        'outputHeight': 2,
        'rotationDegrees': 0,
        'grayscale': false,
        'flipHorizontal': false,
        'jpegQuality': 80,
      }),
      throwsFormatException,
    );
  });
}
