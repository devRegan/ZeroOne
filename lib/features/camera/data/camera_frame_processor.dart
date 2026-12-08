import 'dart:typed_data';

import 'package:image/image.dart' as img;

Uint8List encodeYuv420Frame(Map<String, Object> input) {
  final width = input['width']! as int;
  final height = input['height']! as int;
  final planes = input['planes']! as List<Uint8List>;
  final rowStrides = input['rowStrides']! as List<int>;
  final pixelStrides = input['pixelStrides']! as List<int>;
  if (width <= 0 ||
      height <= 0 ||
      planes.length != 3 ||
      rowStrides.length != 3 ||
      pixelStrides.length != 3) {
    throw const FormatException('Unsupported camera image format.');
  }

  final yPlane = planes[0];
  final uPlane = planes[1];
  final vPlane = planes[2];
  final output = img.Image(width: width, height: height);
  for (var y = 0; y < height; y++) {
    final yRow = y * rowStrides[0];
    final uvY = y ~/ 2;
    for (var x = 0; x < width; x++) {
      final yIndex = yRow + x * pixelStrides[0];
      final uvX = x ~/ 2;
      final uIndex = uvY * rowStrides[1] + uvX * pixelStrides[1];
      final vIndex = uvY * rowStrides[2] + uvX * pixelStrides[2];
      if (yIndex >= yPlane.length ||
          uIndex >= uPlane.length ||
          vIndex >= vPlane.length) {
        throw const FormatException('Camera returned incomplete YUV planes.');
      }

      final luminance = yPlane[yIndex] - 16;
      final u = uPlane[uIndex] - 128;
      final v = vPlane[vIndex] - 128;
      final scaledY = luminance < 0 ? 0 : luminance * 298;
      final red = ((scaledY + 409 * v + 128) >> 8).clamp(0, 255);
      final green = ((scaledY - 100 * u - 208 * v + 128) >> 8).clamp(0, 255);
      final blue = ((scaledY + 516 * u + 128) >> 8).clamp(0, 255);
      output.setPixelRgb(x, y, red, green, blue);
    }
  }

  var transformed = output;
  final rotation = input['rotationDegrees']! as int;
  if (rotation != 0) {
    transformed = img.copyRotate(transformed, angle: rotation);
  }
  final outputWidth = input['outputWidth']! as int;
  final outputHeight = input['outputHeight']! as int;
  if (transformed.width != outputWidth || transformed.height != outputHeight) {
    transformed = img.copyResize(
      transformed,
      width: outputWidth,
      height: outputHeight,
      interpolation: img.Interpolation.average,
    );
  }
  if (input['grayscale']! as bool) {
    transformed = img.grayscale(transformed);
  }
  if (input['flipHorizontal']! as bool) {
    transformed = img.copyFlip(
      transformed,
      direction: img.FlipDirection.horizontal,
    );
  }
  return img.encodeJpg(transformed, quality: input['jpegQuality']! as int);
}

Map<String, Object> cameraFrameJob({
  required int width,
  required int height,
  required List<Uint8List> planes,
  required List<int> rowStrides,
  required List<int> pixelStrides,
  required int outputWidth,
  required int outputHeight,
  required int rotationDegrees,
  required bool grayscale,
  required bool flipHorizontal,
  required int jpegQuality,
}) => {
  'width': width,
  'height': height,
  'planes': planes,
  'rowStrides': rowStrides,
  'pixelStrides': pixelStrides,
  'outputWidth': outputWidth,
  'outputHeight': outputHeight,
  'rotationDegrees': rotationDegrees,
  'grayscale': grayscale,
  'flipHorizontal': flipHorizontal,
  'jpegQuality': jpegQuality,
};
