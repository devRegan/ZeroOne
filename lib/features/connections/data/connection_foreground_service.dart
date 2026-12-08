import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class ConnectionForegroundService {
  static const _methods = MethodChannel(
    'com.zeroone.makerhub/connection_service',
  );
  static const _events = EventChannel(
    'com.zeroone.makerhub/connection_service/events',
  );

  static Stream<void> get disconnectRequests {
    if (!_isAndroid) {
      return const Stream<void>.empty();
    }
    return _events
        .receiveBroadcastStream()
        .where((event) => event == 'disconnect')
        .map((_) {});
  }

  static Future<void> start() async {
    if (_isAndroid) {
      await _methods.invokeMethod<void>('start');
    }
  }

  static Future<void> stop() async {
    if (_isAndroid) {
      await _methods.invokeMethod<void>('stop');
    }
  }

  static Future<void> setKeepScreenOn(bool enabled) async {
    if (_isAndroid) {
      await _methods.invokeMethod<void>('setKeepScreenOn', {
        'enabled': enabled,
      });
    }
  }

  static bool get _isAndroid => !kIsWeb && Platform.isAndroid;
}
