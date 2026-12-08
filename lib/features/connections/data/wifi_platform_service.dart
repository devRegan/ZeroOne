import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class WifiPlatformService {
  const WifiPlatformService();

  static const _channel = MethodChannel('com.zeroone.makerhub/wifi');

  Future<void> acquireMulticastLock() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _channel.invokeMethod<void>('acquireMulticastLock');
    }
  }

  Future<void> releaseMulticastLock() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _channel.invokeMethod<void>('releaseMulticastLock');
    }
  }

  Future<void> openWifiSettings() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError('Opening Wi-Fi settings is Android-only.');
    }
    await _channel.invokeMethod<void>('openWifiSettings');
  }
}
