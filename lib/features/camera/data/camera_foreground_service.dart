import 'package:flutter/services.dart';

abstract interface class CameraForegroundServiceBridge {
  Future<void> start();

  Future<void> stop();
}

final class MethodChannelCameraForegroundService
    implements CameraForegroundServiceBridge {
  static const _channel = MethodChannel('com.zeroone.makerhub/camera_service');

  @override
  Future<void> start() => _channel.invokeMethod<void>('start');

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');
}
