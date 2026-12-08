import 'device_connection.dart';
import '../../projects/domain/models/connection_type.dart';

final class ProjectConnectionStatus {
  const ProjectConnectionStatus({
    this.state = ConnectionState.disconnected,
    this.type,
    this.reconnectAttempt = 0,
    this.lastMessage,
  });

  final ConnectionState state;
  final ConnectionType? type;
  final int reconnectAttempt;
  final String? lastMessage;

  ProjectConnectionStatus copyWith({
    ConnectionState? state,
    ConnectionType? type,
    int? reconnectAttempt,
    String? lastMessage,
  }) {
    return ProjectConnectionStatus(
      state: state ?? this.state,
      type: type ?? this.type,
      reconnectAttempt: reconnectAttempt ?? this.reconnectAttempt,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}
