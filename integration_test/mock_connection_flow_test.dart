import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:maker_hub/app/providers/app_settings_provider.dart';
import 'package:maker_hub/features/connections/data/mock_connection_factory.dart';
import 'package:maker_hub/features/connections/domain/device_connection.dart';
import 'package:maker_hub/features/connections/providers/connection_providers.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/support/test_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app connects, exchanges data, and disconnects with Mock', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding.completed': true});
    final container = await pumpMakerHub(
      tester,
      connectionFactory: const MockConnectionFactory(
        connectionDelay: Duration.zero,
        sensorInterval: Duration(days: 1),
      ),
    );
    await container.read(appSettingsProvider.future);
    final manager = container.read(connectionManagerProvider.notifier);

    await manager.connect(
      'integration-project',
      const ConnectionProfile(type: ConnectionType.mock),
    );
    expect(
      container.read(connectionManagerProvider)['integration-project']?.state,
      ConnectionState.connected,
    );

    final response = manager.watchRawData('integration-project').first;
    await manager.send(
      'integration-project',
      Uint8List.fromList(utf8.encode('integration-ping')),
    );
    expect(utf8.decode(await response), '{"echo":"integration-ping"}');

    await manager.disconnect('integration-project');
    expect(
      container.read(connectionManagerProvider)['integration-project']?.state,
      ConnectionState.disconnected,
    );
  });
}
