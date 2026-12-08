import 'package:freezed_annotation/freezed_annotation.dart';

import 'board_type.dart';
import 'connection_profile.dart';
import 'dashboard_layout.dart';
import '../../../protocol/domain/protocol_settings.dart';

part 'project.freezed.dart';
part 'project.g.dart';

@freezed
abstract class Project with _$Project {
  const factory Project({
    required String id,
    required String name,
    @Default('') String description,
    @Default('memory') String icon,
    required DateTime createdAt,
    required DateTime updatedAt,
    required BoardType boardType,
    ConnectionProfile? connectionProfile,
    @Default(DashboardLayout()) DashboardLayout dashboardLayout,
    @Default('') String notes,
    @Default(ProtocolSettings()) ProtocolSettings protocolSettings,
    @Default(<String>[]) List<String> sensorBindings,
    @Default(false) bool sensorBindingsConfigured,
    @Default(<String>[]) List<String> terminalQuickCommands,
  }) = _Project;

  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);
}
