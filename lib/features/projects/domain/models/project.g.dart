// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Project _$ProjectFromJson(Map<String, dynamic> json) => _Project(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  icon: json['icon'] as String? ?? 'memory',
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  boardType: $enumDecode(_$BoardTypeEnumMap, json['boardType']),
  connectionProfile: json['connectionProfile'] == null
      ? null
      : ConnectionProfile.fromJson(
          json['connectionProfile'] as Map<String, dynamic>,
        ),
  dashboardLayout: json['dashboardLayout'] == null
      ? const DashboardLayout()
      : DashboardLayout.fromJson(
          json['dashboardLayout'] as Map<String, dynamic>,
        ),
  notes: json['notes'] as String? ?? '',
  protocolSettings: json['protocolSettings'] == null
      ? const ProtocolSettings()
      : ProtocolSettings.fromJson(
          json['protocolSettings'] as Map<String, dynamic>,
        ),
  sensorBindings:
      (json['sensorBindings'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  sensorBindingsConfigured: json['sensorBindingsConfigured'] as bool? ?? false,
  terminalQuickCommands:
      (json['terminalQuickCommands'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$ProjectToJson(_Project instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'icon': instance.icon,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'boardType': _$BoardTypeEnumMap[instance.boardType]!,
  'connectionProfile': instance.connectionProfile,
  'dashboardLayout': instance.dashboardLayout,
  'notes': instance.notes,
  'protocolSettings': instance.protocolSettings,
  'sensorBindings': instance.sensorBindings,
  'sensorBindingsConfigured': instance.sensorBindingsConfigured,
  'terminalQuickCommands': instance.terminalQuickCommands,
};

const _$BoardTypeEnumMap = {
  BoardType.arduino: 'arduino',
  BoardType.esp32: 'esp32',
  BoardType.esp8266: 'esp8266',
  BoardType.other: 'other',
};
