import '../../projects/domain/models/connection_profile.dart';
import 'device_connection.dart';

abstract interface class DeviceConnectionFactory {
  DeviceConnection create(ConnectionProfile profile);
}
