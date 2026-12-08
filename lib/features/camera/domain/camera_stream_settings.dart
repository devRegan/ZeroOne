enum CameraResolutionPreset {
  qvga('QVGA', 320, 240),
  vga('VGA', 640, 480),
  hd720('720p', 1280, 720),
  fullHd1080('1080p', 1920, 1080),
  custom('Custom', 640, 480);

  const CameraResolutionPreset(this.label, this.width, this.height);

  final String label;
  final int width;
  final int height;
}

enum CameraPushTransport { tcp, webSocket, httpPost }

final class CameraStreamSettings {
  const CameraStreamSettings({
    this.resolution = CameraResolutionPreset.vga,
    this.customWidth = 640,
    this.customHeight = 480,
    this.framesPerSecond = 10,
    this.jpegQuality = 75,
    this.useFrontCamera = false,
    this.grayscale = false,
    this.rotationDegrees = 0,
    this.flipHorizontal = false,
    this.lowBandwidth = false,
  });

  final CameraResolutionPreset resolution;
  final int customWidth;
  final int customHeight;
  final int framesPerSecond;
  final int jpegQuality;
  final bool useFrontCamera;
  final bool grayscale;
  final int rotationDegrees;
  final bool flipHorizontal;
  final bool lowBandwidth;

  int get outputWidth => lowBandwidth ? 320 : _dimension(isWidth: true);

  int get outputHeight => lowBandwidth ? 240 : _dimension(isWidth: false);

  int get outputFramesPerSecond =>
      lowBandwidth ? framesPerSecond.clamp(1, 8).toInt() : framesPerSecond;

  int get outputJpegQuality =>
      lowBandwidth ? jpegQuality.clamp(25, 45).toInt() : jpegQuality;

  CameraStreamSettings copyWith({
    CameraResolutionPreset? resolution,
    int? customWidth,
    int? customHeight,
    int? framesPerSecond,
    int? jpegQuality,
    bool? useFrontCamera,
    bool? grayscale,
    int? rotationDegrees,
    bool? flipHorizontal,
    bool? lowBandwidth,
  }) => CameraStreamSettings(
    resolution: resolution ?? this.resolution,
    customWidth: customWidth ?? this.customWidth,
    customHeight: customHeight ?? this.customHeight,
    framesPerSecond: framesPerSecond ?? this.framesPerSecond,
    jpegQuality: jpegQuality ?? this.jpegQuality,
    useFrontCamera: useFrontCamera ?? this.useFrontCamera,
    grayscale: grayscale ?? this.grayscale,
    rotationDegrees: rotationDegrees ?? this.rotationDegrees,
    flipHorizontal: flipHorizontal ?? this.flipHorizontal,
    lowBandwidth: lowBandwidth ?? this.lowBandwidth,
  );

  String? validate() {
    if (customWidth < 160 || customWidth > 1920) {
      return 'Custom width must be between 160 and 1920 pixels.';
    }
    if (customHeight < 120 || customHeight > 1080) {
      return 'Custom height must be between 120 and 1080 pixels.';
    }
    if (framesPerSecond < 1 || framesPerSecond > 30) {
      return 'FPS must be between 1 and 30.';
    }
    if (jpegQuality < 20 || jpegQuality > 95) {
      return 'JPEG quality must be between 20 and 95.';
    }
    if (![0, 90, 180, 270].contains(rotationDegrees)) {
      return 'Rotation must be 0, 90, 180, or 270 degrees.';
    }
    return null;
  }

  int _dimension({required bool isWidth}) {
    if (resolution == CameraResolutionPreset.custom) {
      return isWidth ? customWidth : customHeight;
    }
    return isWidth ? resolution.width : resolution.height;
  }
}
