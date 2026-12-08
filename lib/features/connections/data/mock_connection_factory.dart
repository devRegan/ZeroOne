import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../domain/device_connection.dart';
import '../domain/device_connection_factory.dart';
import 'mock_connection.dart';

class MockConnectionFactory implements DeviceConnectionFactory {
  const MockConnectionFactory({
    this.connectionDelay = const Duration(milliseconds: 80),
    this.sensorInterval = const Duration(seconds: 1),
  });

  final Duration connectionDelay;
  final Duration sensorInterval;

  @override
  DeviceConnection create(ConnectionProfile profile) {
    if (profile.type != ConnectionType.mock) {
      throw UnsupportedError(
        'The ${profile.type.label} transport is not available yet.',
      );
    }
    return MockConnection(
      connectionDelay: connectionDelay,
      sensorInterval: sensorInterval,
    );
  }
}
