import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/camera/domain/camera_stream_settings.dart';

void main() {
  test('lower-bandwidth mode caps output size, FPS, and JPEG quality', () {
    const settings = CameraStreamSettings(
      resolution: CameraResolutionPreset.fullHd1080,
      framesPerSecond: 24,
      jpegQuality: 80,
      lowBandwidth: true,
    );

    expect(settings.outputWidth, 320);
    expect(settings.outputHeight, 240);
    expect(settings.outputFramesPerSecond, 8);
    expect(settings.outputJpegQuality, 45);
  });

  test('custom output dimensions and rotation are validated', () {
    const settings = CameraStreamSettings(
      resolution: CameraResolutionPreset.custom,
      customWidth: 800,
      customHeight: 600,
      rotationDegrees: 90,
    );
    expect(settings.validate(), isNull);
    expect(settings.outputWidth, 800);
    expect(settings.outputHeight, 600);

    expect(settings.copyWith(customWidth: 100).validate(), contains('width'));
    expect(
      settings.copyWith(rotationDegrees: 45).validate(),
      contains('Rotation'),
    );
  });
}
