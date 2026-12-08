enum PermissionPurpose {
  bluetoothConnection,
  bluetoothClassicConnection,
  wifiDiscovery,
  localNetworkConnection,
  cameraStreaming,
  backgroundNotifications,
  usbDevice,
}

enum RuntimePermission {
  bluetoothScan,
  bluetoothConnect,
  nearbyWifiDevices,
  location,
  localNetwork,
  camera,
  notifications,
}

final class PermissionRequirement {
  const PermissionRequirement({
    required this.permission,
    required this.label,
    required this.reason,
  });

  final RuntimePermission permission;
  final String label;
  final String reason;
}

final class PermissionRequestOutcome {
  const PermissionRequestOutcome({
    required this.granted,
    this.deniedPermission,
    this.permanentlyDenied = false,
  });

  final bool granted;
  final RuntimePermission? deniedPermission;
  final bool permanentlyDenied;
}

bool isRuntimePermissionRequired(
  PermissionPurpose purpose,
  RuntimePermission permission,
  int? androidApiLevel,
) => switch (permission) {
  RuntimePermission.bluetoothScan || RuntimePermission.bluetoothConnect =>
    androidApiLevel == null || androidApiLevel >= 31,
  RuntimePermission.nearbyWifiDevices =>
    androidApiLevel == null || androidApiLevel >= 33,
  RuntimePermission.location =>
    androidApiLevel != null &&
        (purpose == PermissionPurpose.bluetoothConnection
            ? androidApiLevel < 31
            : androidApiLevel < 33),
  RuntimePermission.localNetwork =>
    androidApiLevel != null && androidApiLevel >= 37,
  RuntimePermission.notifications =>
    androidApiLevel == null || androidApiLevel >= 33,
  RuntimePermission.camera => true,
};

abstract interface class ConnectionPermissionService {
  List<PermissionRequirement> requirementsFor(PermissionPurpose purpose);

  Future<PermissionRequestOutcome> request(PermissionPurpose purpose);
}

extension PermissionPurposeDetails on PermissionPurpose {
  String get title => switch (this) {
    PermissionPurpose.bluetoothConnection => 'Connect over Bluetooth',
    PermissionPurpose.bluetoothClassicConnection =>
      'Connect to a paired Bluetooth device',
    PermissionPurpose.wifiDiscovery => 'Discover nearby Wi-Fi devices',
    PermissionPurpose.localNetworkConnection => 'Connect on your local network',
    PermissionPurpose.cameraStreaming => 'Share your camera',
    PermissionPurpose.backgroundNotifications => 'Background connection alerts',
    PermissionPurpose.usbDevice => 'Connect a USB device',
  };

  String get explanation => switch (this) {
    PermissionPurpose.bluetoothConnection =>
      'ZeroOne needs nearby-device access to scan for boards and connect '
          'to a selected Bluetooth device.',
    PermissionPurpose.bluetoothClassicConnection =>
      'ZeroOne needs access to Bluetooth devices that you have already '
          'paired in Android settings.',
    PermissionPurpose.wifiDiscovery =>
      'ZeroOne needs nearby Wi-Fi access to discover boards on your network. '
          'Older Android versions may also require location access for scans.',
    PermissionPurpose.localNetworkConnection =>
      'ZeroOne needs local-network access to communicate with a board on '
          'your Wi-Fi network. This does not grant internet access to the board.',
    PermissionPurpose.cameraStreaming =>
      'Camera access is used only when you start sharing the phone camera '
          'with a hardware project.',
    PermissionPurpose.backgroundNotifications =>
      'Notifications keep you informed when camera sharing continues in the '
          'background or a connection disconnects or reconnects.',
    PermissionPurpose.usbDevice =>
      'Android asks for access to each USB device in its system dialog. '
          'ZeroOne does not need a separate runtime permission for USB serial.',
  };

  List<PermissionRequirement> get requirements => switch (this) {
    PermissionPurpose.bluetoothConnection => const [
      PermissionRequirement(
        permission: RuntimePermission.bluetoothScan,
        label: 'Nearby Bluetooth devices',
        reason: 'Scan for compatible maker boards.',
      ),
      PermissionRequirement(
        permission: RuntimePermission.bluetoothConnect,
        label: 'Bluetooth connection',
        reason: 'Connect to a selected or already-paired board.',
      ),
      PermissionRequirement(
        permission: RuntimePermission.location,
        label: 'Location (Android 11 and earlier)',
        reason: 'Android 11 and earlier require location access for BLE scans.',
      ),
    ],
    PermissionPurpose.bluetoothClassicConnection => const [
      PermissionRequirement(
        permission: RuntimePermission.bluetoothConnect,
        label: 'Bluetooth connection',
        reason: 'Connect to a previously paired HC-05, HC-06, or ESP32.',
      ),
    ],
    PermissionPurpose.wifiDiscovery => const [
      PermissionRequirement(
        permission: RuntimePermission.nearbyWifiDevices,
        label: 'Nearby Wi-Fi devices',
        reason: 'Discover devices on the local Wi-Fi network.',
      ),
      PermissionRequirement(
        permission: RuntimePermission.location,
        label: 'Location (Android 12 and earlier)',
        reason: 'Some older Android versions require location for Wi-Fi scans.',
      ),
    ],
    PermissionPurpose.localNetworkConnection => const [
      PermissionRequirement(
        permission: RuntimePermission.localNetwork,
        label: 'Local network',
        reason: 'Reach a maker board on the local network (Android 17+).',
      ),
    ],
    PermissionPurpose.cameraStreaming => const [
      PermissionRequirement(
        permission: RuntimePermission.camera,
        label: 'Camera',
        reason: 'Capture video only while camera sharing is active.',
      ),
    ],
    PermissionPurpose.backgroundNotifications => const [
      PermissionRequirement(
        permission: RuntimePermission.notifications,
        label: 'Notifications',
        reason: 'Show the ongoing camera-sharing service notification.',
      ),
    ],
    PermissionPurpose.usbDevice => const [],
  };
}
