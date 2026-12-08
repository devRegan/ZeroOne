import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../domain/permission_purpose.dart';

enum RuntimePermissionStatus { granted, denied, permanentlyDenied, restricted }

abstract interface class RuntimePermissionGateway {
  Future<RuntimePermissionStatus> status(RuntimePermission permission);

  Future<RuntimePermissionStatus> request(RuntimePermission permission);
}

abstract interface class AndroidApiLevelProvider {
  Future<int?> getApiLevel();
}

class DeviceInfoAndroidApiLevelProvider implements AndroidApiLevelProvider {
  const DeviceInfoAndroidApiLevelProvider();

  @override
  Future<int?> getApiLevel() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    return (await DeviceInfoPlugin().androidInfo).version.sdkInt;
  }
}

class PermissionHandlerGateway implements RuntimePermissionGateway {
  const PermissionHandlerGateway();

  @override
  Future<RuntimePermissionStatus> status(RuntimePermission permission) async {
    return _convert(await _platformPermission(permission).status);
  }

  @override
  Future<RuntimePermissionStatus> request(RuntimePermission permission) async {
    return _convert(await _platformPermission(permission).request());
  }

  Permission _platformPermission(RuntimePermission permission) =>
      switch (permission) {
        RuntimePermission.bluetoothScan => Permission.bluetoothScan,
        RuntimePermission.bluetoothConnect => Permission.bluetoothConnect,
        RuntimePermission.nearbyWifiDevices => Permission.nearbyWifiDevices,
        RuntimePermission.location => Permission.locationWhenInUse,
        RuntimePermission.localNetwork => Permission.accessLocalNetwork,
        RuntimePermission.camera => Permission.camera,
        RuntimePermission.notifications => Permission.notification,
      };

  RuntimePermissionStatus _convert(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited => RuntimePermissionStatus.granted,
    PermissionStatus.permanentlyDenied =>
      RuntimePermissionStatus.permanentlyDenied,
    PermissionStatus.restricted => RuntimePermissionStatus.restricted,
    _ => RuntimePermissionStatus.denied,
  };
}

class PermissionHandlerConnectionPermissionService
    implements ConnectionPermissionService {
  const PermissionHandlerConnectionPermissionService({
    required this.gateway,
    required this.androidApiLevelProvider,
  });

  final RuntimePermissionGateway gateway;
  final AndroidApiLevelProvider androidApiLevelProvider;

  @override
  List<PermissionRequirement> requirementsFor(PermissionPurpose purpose) =>
      purpose.requirements;

  @override
  Future<PermissionRequestOutcome> request(PermissionPurpose purpose) async {
    final apiLevel =
        purpose == PermissionPurpose.bluetoothConnection ||
            purpose == PermissionPurpose.bluetoothClassicConnection ||
            purpose == PermissionPurpose.wifiDiscovery ||
            purpose == PermissionPurpose.localNetworkConnection ||
            purpose == PermissionPurpose.backgroundNotifications
        ? await androidApiLevelProvider.getApiLevel()
        : null;
    for (final requirement in requirementsFor(purpose)) {
      if (!isRuntimePermissionRequired(
        purpose,
        requirement.permission,
        apiLevel,
      )) {
        continue;
      }
      final current = await gateway.status(requirement.permission);
      if (current == RuntimePermissionStatus.granted) {
        continue;
      }

      final result = await gateway.request(requirement.permission);
      if (result != RuntimePermissionStatus.granted) {
        return PermissionRequestOutcome(
          granted: false,
          deniedPermission: requirement.permission,
          permanentlyDenied:
              result == RuntimePermissionStatus.permanentlyDenied,
        );
      }
    }
    return const PermissionRequestOutcome(granted: true);
  }
}
