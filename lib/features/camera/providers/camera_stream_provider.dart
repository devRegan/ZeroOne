import 'dart:async';
import 'dart:isolate';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/camera_foreground_service.dart';
import '../data/camera_frame_processor.dart';
import '../data/camera_frame_pusher.dart';
import '../data/mjpeg_camera_server.dart';
import '../domain/camera_stream_settings.dart';

final cameraForegroundServiceProvider = Provider<CameraForegroundServiceBridge>(
  (ref) => MethodChannelCameraForegroundService(),
);

final cameraStreamSessionProvider = Provider<CameraStreamSession>((ref) {
  final session = CameraStreamSession(
    foregroundService: ref.watch(cameraForegroundServiceProvider),
  );
  ref.onDispose(session.dispose);
  return session;
});

enum CameraStreamMode { mjpegServer, push, snapshot }

final class CameraStreamSession extends ChangeNotifier
    with WidgetsBindingObserver {
  CameraStreamSession({required this._foregroundService}) {
    WidgetsBinding.instance.addObserver(this);
  }

  final CameraForegroundServiceBridge _foregroundService;
  CameraStreamSettings settings = const CameraStreamSettings();
  CameraController? cameraController;
  MjpegCameraServer? _server;
  CameraFramePusher? _pusher;
  Timer? _statsTimer;
  Uint8List? _latestFrame;
  DateTime _lastAcceptedFrame = DateTime.fromMillisecondsSinceEpoch(0);
  bool _processingFrame = false;
  int _cameraGeneration = 0;
  bool _busy = false;
  bool _streaming = false;
  bool _serviceStarted = false;
  bool _disposed = false;
  CameraStreamMode? _mode;
  int _clientCount = 0;
  int _framesSinceUpdate = 0;
  int _bytesSinceUpdate = 0;
  double framesPerSecond = 0;
  double kilobitsPerSecond = 0;
  String? errorMessage;

  bool get isBusy => _busy;
  bool get isStreaming => _streaming;
  bool get isPreviewing => cameraController?.value.isInitialized ?? false;
  int get connectedClients => _clientCount;
  Uint8List? get latestFrame => _latestFrame;
  int? get serverPort => _server?.port;
  CameraStreamMode? get streamMode => _mode;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive && !_streaming) {
      unawaited(stopPreview());
    }
  }

  Future<void> startPreview() async {
    if (_busy || isPreviewing) return;
    await _initializeCamera();
  }

  Future<void> startStreaming({
    required CameraStreamMode mode,
    required int port,
    CameraPushTransport? pushTransport,
    Uri? pushEndpoint,
  }) async {
    if (_streaming) throw StateError('Camera streaming is already active.');
    if (mode == CameraStreamMode.snapshot) {
      throw StateError('Use captureSnapshot for snapshot mode.');
    }
    await startPreview();
    if (!isPreviewing) throw StateError('The camera preview did not start.');
    _busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _foregroundService.start();
      _serviceStarted = true;
      if (mode == CameraStreamMode.mjpegServer) {
        final server = MjpegCameraServer(
          latestFrame: () => _latestFrame,
          framesPerSecond: () => settings.outputFramesPerSecond,
          onClientCountChanged: (count) {
            _clientCount = count;
            _safeNotify();
          },
          onBytesSent: (bytes) => _bytesSinceUpdate += bytes,
        );
        await server.start(port);
        _server = server;
      } else {
        if (pushTransport == null || pushEndpoint == null) {
          throw const FormatException('Choose a push transport and endpoint.');
        }
        final pusher = CameraFramePusher(pushTransport, pushEndpoint);
        await pusher.connect();
        _pusher = pusher;
        _clientCount = 1;
      }
      _mode = mode;
      _streaming = true;
      _framesSinceUpdate = 0;
      _bytesSinceUpdate = 0;
      _statsTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        framesPerSecond = _framesSinceUpdate.toDouble();
        kilobitsPerSecond = _bytesSinceUpdate * 8 / 1000;
        _framesSinceUpdate = 0;
        _bytesSinceUpdate = 0;
        _safeNotify();
      });
    } catch (error) {
      try {
        await _closeStreamTargets();
      } finally {
        await _stopForegroundService();
      }
      errorMessage = error.toString();
      rethrow;
    } finally {
      _busy = false;
      _safeNotify();
    }
  }

  Future<void> stopStreaming() async {
    if (!_streaming && !_serviceStarted) return;
    _busy = true;
    _streaming = false;
    _mode = null;
    _clientCount = 0;
    _statsTimer?.cancel();
    _statsTimer = null;
    notifyListeners();
    try {
      await _closeStreamTargets();
    } finally {
      try {
        await _stopForegroundService();
      } finally {
        _busy = false;
        _safeNotify();
      }
    }
  }

  Future<void> stopPreview() async {
    if (_streaming) {
      throw StateError('Stop camera sharing before stopping the preview.');
    }
    await _disposeCameraController();
    _latestFrame = null;
    _safeNotify();
  }

  Future<Uint8List> captureSnapshot({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (!isPreviewing) await startPreview();
    final deadline = DateTime.now().add(timeout);
    while (_latestFrame == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    final frame = _latestFrame;
    if (frame == null) {
      throw TimeoutException('The camera did not produce a snapshot in time.');
    }
    return Uint8List.fromList(frame);
  }

  Future<void> updateSettings(CameraStreamSettings next) async {
    final validationError = next.validate();
    if (validationError != null) {
      throw ArgumentError(validationError);
    }
    final oldSource = _sourcePreset(settings);
    final oldFrontCamera = settings.useFrontCamera;
    settings = next;
    _safeNotify();
    if (isPreviewing &&
        (oldSource != _sourcePreset(next) ||
            oldFrontCamera != next.useFrontCamera)) {
      try {
        await _initializeCamera();
      } catch (_) {
        if (_streaming) await stopStreaming();
        rethrow;
      }
    }
  }

  Future<List<NetworkInterface>> localIpv4Interfaces() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
      includeLinkLocal: false,
    );
    return interfaces
        .where(
          (interface) => interface.addresses.any(
            (address) => _isPrivateIpv4(address.address),
          ),
        )
        .toList(growable: false);
  }

  Future<void> _initializeCamera() async {
    if (_busy) return;
    _busy = true;
    errorMessage = null;
    notifyListeners();
    CameraController? candidate;
    try {
      await _disposeCameraController();
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('No camera was found on this phone.');
      }
      final desiredDirection = settings.useFrontCamera
          ? CameraLensDirection.front
          : CameraLensDirection.back;
      final description = cameras.cast<CameraDescription?>().firstWhere(
        (camera) => camera?.lensDirection == desiredDirection,
        orElse: () => cameras.first,
      )!;
      _latestFrame = null;
      _lastAcceptedFrame = DateTime.fromMillisecondsSinceEpoch(0);
      candidate = CameraController(
        description,
        _sourcePreset(settings),
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await candidate.initialize();
      cameraController = candidate;
      await candidate.startImageStream(_onCameraImage);
      candidate = null;
    } catch (error) {
      await candidate?.dispose();
      cameraController = null;
      errorMessage = error.toString();
      rethrow;
    } finally {
      _busy = false;
      _safeNotify();
    }
  }

  void _onCameraImage(CameraImage image) {
    if (_disposed || _processingFrame) return;
    final now = DateTime.now();
    final frameInterval = Duration(
      milliseconds: (1000 / settings.outputFramesPerSecond).round(),
    );
    if (now.difference(_lastAcceptedFrame) < frameInterval) return;
    _lastAcceptedFrame = now;
    _processingFrame = true;
    final generation = _cameraGeneration;

    final job = cameraFrameJob(
      width: image.width,
      height: image.height,
      planes: image.planes
          .map((plane) => Uint8List.fromList(plane.bytes))
          .toList(growable: false),
      rowStrides: image.planes
          .map((plane) => plane.bytesPerRow)
          .toList(growable: false),
      pixelStrides: image.planes
          .map((plane) => plane.bytesPerPixel ?? 1)
          .toList(growable: false),
      outputWidth: settings.outputWidth,
      outputHeight: settings.outputHeight,
      rotationDegrees: settings.rotationDegrees,
      grayscale: settings.grayscale,
      flipHorizontal: settings.flipHorizontal,
      jpegQuality: settings.outputJpegQuality,
    );
    unawaited(_processFrame(job, generation));
  }

  Future<void> _processFrame(Map<String, Object> job, int generation) async {
    try {
      final frame = await Isolate.run(() => encodeYuv420Frame(job));
      if (_disposed || generation != _cameraGeneration) return;
      _latestFrame = frame;
      if (_streaming) _framesSinceUpdate++;
      if (_streaming && _mode == CameraStreamMode.push) {
        await _pusher!.sendFrame(frame);
        _bytesSinceUpdate += frame.length;
      }
    } catch (error) {
      if (_disposed || generation != _cameraGeneration) return;
      errorMessage = 'Camera frame processing failed: $error';
      _safeNotify();
      if (_streaming) unawaited(stopStreaming());
    } finally {
      _processingFrame = false;
    }
  }

  Future<void> _closeStreamTargets() async {
    _statsTimer?.cancel();
    _statsTimer = null;
    final server = _server;
    _server = null;
    final pusher = _pusher;
    _pusher = null;
    try {
      await server?.stop();
    } finally {
      await pusher?.close();
    }
  }

  Future<void> _stopForegroundService() async {
    if (!_serviceStarted) return;
    _serviceStarted = false;
    await _foregroundService.stop();
  }

  Future<void> _disposeCameraController() async {
    _cameraGeneration++;
    final controller = cameraController;
    cameraController = null;
    if (controller == null) return;
    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
    await controller.dispose();
  }

  ResolutionPreset _sourcePreset(CameraStreamSettings value) {
    if (value.lowBandwidth) return ResolutionPreset.low;
    return switch (value.resolution) {
      CameraResolutionPreset.qvga => ResolutionPreset.low,
      CameraResolutionPreset.vga => ResolutionPreset.medium,
      CameraResolutionPreset.hd720 => ResolutionPreset.high,
      CameraResolutionPreset.fullHd1080 ||
      CameraResolutionPreset.custom => ResolutionPreset.veryHigh,
    };
  }

  bool _isPrivateIpv4(String address) =>
      address.startsWith('10.') ||
      address.startsWith('192.168.') ||
      RegExp(r'^172\.(1[6-9]|2[0-9]|3[01])\.').hasMatch(address);

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _statsTimer?.cancel();
    unawaited(_releaseResources());
    super.dispose();
  }

  Future<void> _releaseResources() async {
    try {
      await _closeStreamTargets();
    } finally {
      try {
        await _stopForegroundService();
      } finally {
        await _disposeCameraController();
      }
    }
  }
}
