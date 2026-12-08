import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maker_hub/app/providers/app_settings_provider.dart';
import 'package:maker_hub/features/connections/data/connection_permission_service.dart';
import 'package:maker_hub/features/connections/data/mock_connection.dart';
import 'package:maker_hub/features/connections/data/mock_connection_factory.dart';
import 'package:maker_hub/features/connections/domain/device_connection.dart'
    as device_connection;
import 'package:maker_hub/features/connections/domain/permission_purpose.dart';
import 'package:maker_hub/features/connections/domain/reconnect_policy.dart';
import 'package:maker_hub/features/connections/providers/connection_providers.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('emergency stop sends the dashboard configured stop payload', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        deviceConnectionFactoryProvider.overrideWithValue(
          const MockConnectionFactory(
            connectionDelay: Duration.zero,
            sensorInterval: Duration(days: 1),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appSettingsProvider.future);
    final manager = container.read(connectionManagerProvider.notifier);
    await manager.connect(
      'project-1',
      const ConnectionProfile(type: ConnectionType.mock),
    );
    manager.configureStopCommands('project-1', [
      Uint8List.fromList(utf8.encode('DRIVE 0,0')),
    ]);

    final response = manager.watchRawData('project-1').first;
    await manager.emergencyStop('project-1');

    expect(utf8.decode(await response), '{"echo":"DRIVE 0,0"}');
    await manager.disconnect('project-1');
  });

  test('configured stop command is sent before manual disconnect', () async {
    SharedPreferences.setMockInitialValues({
      'app_settings.stop_on_disconnect': true,
    });
    final container = ProviderContainer(
      overrides: [
        deviceConnectionFactoryProvider.overrideWithValue(
          const MockConnectionFactory(
            connectionDelay: Duration.zero,
            sensorInterval: Duration(days: 1),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appSettingsProvider.future);
    final manager = container.read(connectionManagerProvider.notifier);
    await manager.connect(
      'project-1',
      const ConnectionProfile(type: ConnectionType.mock),
    );

    final response = manager.watchRawData('project-1').first;
    await manager.disconnect('project-1');

    expect(utf8.decode(await response), '{"echo":"STOP\\n"}');
  });

  test('configured heartbeat payload is sent periodically', () async {
    SharedPreferences.setMockInitialValues({
      'app_settings.heartbeat_enabled': true,
      'app_settings.heartbeat_payload': 'PING\n',
      'app_settings.heartbeat_interval': 1,
    });
    final container = ProviderContainer(
      overrides: [
        deviceConnectionFactoryProvider.overrideWithValue(
          const MockConnectionFactory(
            connectionDelay: Duration.zero,
            sensorInterval: Duration(days: 1),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appSettingsProvider.future);
    final manager = container.read(connectionManagerProvider.notifier);
    await manager.connect(
      'project-1',
      const ConnectionProfile(type: ConnectionType.mock),
    );

    final heartbeatResponse = manager
        .watchRawData('project-1')
        .first
        .timeout(const Duration(seconds: 2));
    expect(utf8.decode(await heartbeatResponse), '{"echo":"PING\\n"}');
    await manager.disconnect('project-1');
  });

  test('mock connection echoes messages and emits sensor data', () async {
    final connection = MockConnection(
      connectionDelay: Duration.zero,
      sensorInterval: const Duration(milliseconds: 5),
    );
    final received = <String>[];
    final states = <device_connection.ConnectionState>[];
    final incomingSubscription = connection.incoming.listen(
      (bytes) => received.add(utf8.decode(bytes)),
    );
    final stateSubscription = connection.state.listen(states.add);

    await connection.connect();
    await connection.send(Uint8List.fromList(utf8.encode('ping')));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(received, contains('{"echo":"ping"}'));
    expect(received.any((message) => message.contains('"sensor"')), isTrue);
    expect(states, contains(device_connection.ConnectionState.connected));

    connection.simulateDrop();
    expect(states, contains(device_connection.ConnectionState.disconnected));
    await connection.disconnect();
    await incomingSubscription.cancel();
    await stateSubscription.cancel();
  });

  test(
    'manager reconnects after a simulated drop and forwards payloads',
    () async {
      final container = ProviderContainer(
        overrides: [
          deviceConnectionFactoryProvider.overrideWithValue(
            const MockConnectionFactory(
              connectionDelay: Duration.zero,
              sensorInterval: Duration(days: 1),
            ),
          ),
          reconnectPolicyProvider.overrideWithValue(
            const ReconnectPolicy(
              baseDelay: Duration(milliseconds: 5),
              maxDelay: Duration(milliseconds: 10),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final observedStates = <device_connection.ConnectionState>[];
      final subscription = container.listen(connectionManagerProvider, (
        previous,
        next,
      ) {
        final nextState = next['project-1']?.state;
        if (nextState != null) {
          observedStates.add(nextState);
        }
      });
      addTearDown(subscription.close);
      final manager = container.read(connectionManagerProvider.notifier);
      const profile = ConnectionProfile(
        type: ConnectionType.mock,
        autoReconnect: true,
      );

      await manager.connect('project-1', profile);
      expect(
        container.read(connectionManagerProvider)['project-1']?.state,
        device_connection.ConnectionState.connected,
      );

      final rawIncoming = manager.watchRawData('project-1').first;
      await manager.send('project-1', Uint8List.fromList(utf8.encode('ping')));
      expect(utf8.decode(await rawIncoming), '{"echo":"ping"}');
      expect(
        container.read(connectionManagerProvider)['project-1']!.lastMessage,
        '{"echo":"ping"}',
      );

      manager.simulateDrop('project-1');
      expect(
        container.read(connectionManagerProvider)['project-1']?.state,
        device_connection.ConnectionState.reconnecting,
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(
        container.read(connectionManagerProvider)['project-1']?.state,
        device_connection.ConnectionState.connected,
      );
      expect(
        observedStates,
        contains(device_connection.ConnectionState.reconnecting),
      );

      await manager.disconnect('project-1');
      expect(
        container.read(connectionManagerProvider)['project-1']?.state,
        device_connection.ConnectionState.disconnected,
      );
    },
  );

  test('manual disconnect cancels a pending retry', () async {
    final container = ProviderContainer(
      overrides: [
        deviceConnectionFactoryProvider.overrideWithValue(
          const MockConnectionFactory(
            connectionDelay: Duration.zero,
            sensorInterval: Duration(days: 1),
          ),
        ),
        reconnectPolicyProvider.overrideWithValue(
          const ReconnectPolicy(
            baseDelay: Duration(milliseconds: 30),
            maxDelay: Duration(milliseconds: 30),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final manager = container.read(connectionManagerProvider.notifier);
    await manager.connect(
      'project-1',
      const ConnectionProfile(type: ConnectionType.mock, autoReconnect: true),
    );

    manager.simulateDrop('project-1');
    await manager.disconnect('project-1');
    await Future<void>.delayed(const Duration(milliseconds: 60));

    expect(
      container.read(connectionManagerProvider)['project-1']?.state,
      device_connection.ConnectionState.disconnected,
    );
  });

  test(
    'permission service asks only for permissions used by the purpose',
    () async {
      final gateway = _FakePermissionGateway();
      final service = PermissionHandlerConnectionPermissionService(
        gateway: gateway,
        androidApiLevelProvider: _FakeAndroidApiLevelProvider(32),
      );

      final result = await service.request(PermissionPurpose.wifiDiscovery);

      expect(result.granted, isTrue);
      expect(gateway.requested, [RuntimePermission.location]);
    },
  );

  test('camera sharing requests camera permission only for preview use', () {
    final service = PermissionHandlerConnectionPermissionService(
      gateway: _FakePermissionGateway(),
      androidApiLevelProvider: _FakeAndroidApiLevelProvider(37),
    );

    expect(
      service
          .requirementsFor(PermissionPurpose.cameraStreaming)
          .map((requirement) => requirement.permission),
      [RuntimePermission.camera],
    );
  });

  test('Bluetooth Classic permission does not request scan access', () async {
    final gateway = _FakePermissionGateway();
    final service = PermissionHandlerConnectionPermissionService(
      gateway: gateway,
      androidApiLevelProvider: _FakeAndroidApiLevelProvider(37),
    );

    final result = await service.request(
      PermissionPurpose.bluetoothClassicConnection,
    );

    expect(result.granted, isTrue);
    expect(gateway.requested, [RuntimePermission.bluetoothConnect]);
  });

  test(
    'BLE scanning requests legacy location permission on Android 11',
    () async {
      final gateway = _FakePermissionGateway();
      final service = PermissionHandlerConnectionPermissionService(
        gateway: gateway,
        androidApiLevelProvider: _FakeAndroidApiLevelProvider(30),
      );

      final result = await service.request(
        PermissionPurpose.bluetoothConnection,
      );

      expect(result.granted, isTrue);
      expect(gateway.requested, [RuntimePermission.location]);
    },
  );

  test('Android 13 Wi-Fi discovery skips the legacy location prompt', () async {
    final gateway = _FakePermissionGateway();
    final service = PermissionHandlerConnectionPermissionService(
      gateway: gateway,
      androidApiLevelProvider: _FakeAndroidApiLevelProvider(33),
    );

    final result = await service.request(PermissionPurpose.wifiDiscovery);

    expect(result.granted, isTrue);
    expect(gateway.requested, [RuntimePermission.nearbyWifiDevices]);
  });

  test('local network permission is Android 17-only', () async {
    final oldAndroidGateway = _FakePermissionGateway();
    final oldAndroidService = PermissionHandlerConnectionPermissionService(
      gateway: oldAndroidGateway,
      androidApiLevelProvider: _FakeAndroidApiLevelProvider(36),
    );
    final android17Gateway = _FakePermissionGateway();
    final android17Service = PermissionHandlerConnectionPermissionService(
      gateway: android17Gateway,
      androidApiLevelProvider: _FakeAndroidApiLevelProvider(37),
    );

    expect(
      (await oldAndroidService.request(
        PermissionPurpose.localNetworkConnection,
      )).granted,
      isTrue,
    );
    expect(oldAndroidGateway.requested, isEmpty);
    expect(
      (await android17Service.request(PermissionPurpose.localNetworkConnection))
          .granted,
      isTrue,
    );
    expect(android17Gateway.requested, [RuntimePermission.localNetwork]);
  });

  test(
    'permission denial stops the flow and reports permanent denial',
    () async {
      final gateway = _FakePermissionGateway(
        requestResults: {
          RuntimePermission.bluetoothScan:
              RuntimePermissionStatus.permanentlyDenied,
        },
      );
      final service = PermissionHandlerConnectionPermissionService(
        gateway: gateway,
        androidApiLevelProvider: _FakeAndroidApiLevelProvider(37),
      );

      final result = await service.request(
        PermissionPurpose.bluetoothConnection,
      );

      expect(result.granted, isFalse);
      expect(result.deniedPermission, RuntimePermission.bluetoothScan);
      expect(result.permanentlyDenied, isTrue);
      expect(gateway.requested, [RuntimePermission.bluetoothScan]);
    },
  );

  test('reconnect delay doubles and is capped', () {
    const policy = ReconnectPolicy(
      baseDelay: Duration(seconds: 1),
      maxDelay: Duration(seconds: 4),
    );

    expect(policy.delayForAttempt(1), const Duration(seconds: 1));
    expect(policy.delayForAttempt(2), const Duration(seconds: 2));
    expect(policy.delayForAttempt(3), const Duration(seconds: 4));
    expect(policy.delayForAttempt(8), const Duration(seconds: 4));
  });
}

class _FakePermissionGateway implements RuntimePermissionGateway {
  _FakePermissionGateway({this.requestResults = const {}});

  final Map<RuntimePermission, RuntimePermissionStatus> requestResults;
  final List<RuntimePermission> requested = [];

  @override
  Future<RuntimePermissionStatus> status(RuntimePermission permission) async =>
      RuntimePermissionStatus.denied;

  @override
  Future<RuntimePermissionStatus> request(RuntimePermission permission) async {
    requested.add(permission);
    return requestResults[permission] ?? RuntimePermissionStatus.granted;
  }
}

class _FakeAndroidApiLevelProvider implements AndroidApiLevelProvider {
  const _FakeAndroidApiLevelProvider(this.apiLevel);

  final int apiLevel;

  @override
  Future<int?> getApiLevel() async => apiLevel;
}
