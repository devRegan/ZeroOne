// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_layout.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DashboardWidgetConfig _$DashboardWidgetConfigFromJson(
  Map<String, dynamic> json,
) => _DashboardWidgetConfig(
  id: json['id'] as String,
  type: json['type'] as String,
  order: (json['order'] as num?)?.toInt() ?? 0,
  label: json['label'] as String? ?? '',
  icon: json['icon'] as String? ?? 'tune',
  color: (json['color'] as num?)?.toInt() ?? 0xff00bcd4,
  x: (json['x'] as num?)?.toInt() ?? 0,
  y: (json['y'] as num?)?.toInt() ?? 0,
  width: (json['width'] as num?)?.toInt() ?? 1,
  height: (json['height'] as num?)?.toInt() ?? 1,
  commandTemplate: json['commandTemplate'] as String? ?? '',
  releaseCommandTemplate: json['releaseCommandTemplate'] as String? ?? '',
  stopCommandTemplate: json['stopCommandTemplate'] as String? ?? '',
  commandFormat: json['commandFormat'] as String? ?? 'template',
  dataBinding: json['dataBinding'] as String? ?? '',
  unit: json['unit'] as String? ?? '',
  minValue: (json['minValue'] as num?)?.toDouble() ?? 0,
  maxValue: (json['maxValue'] as num?)?.toDouble() ?? 100,
  initialValue: (json['initialValue'] as num?)?.toDouble() ?? 0,
  step: (json['step'] as num?)?.toDouble() ?? 1,
  deadZone: (json['deadZone'] as num?)?.toDouble() ?? 0.12,
  phoneSensorSource: json['phoneSensorSource'] as String? ?? 'tilt',
  sensitivity: (json['sensitivity'] as num?)?.toDouble() ?? 1,
  invertX: json['invertX'] as bool? ?? false,
  invertY: json['invertY'] as bool? ?? false,
  voiceCommandMappings:
      (json['voiceCommandMappings'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  rateLimitMs: (json['rateLimitMs'] as num?)?.toInt() ?? 100,
  repeatIntervalMs: (json['repeatIntervalMs'] as num?)?.toInt() ?? 150,
  momentary: json['momentary'] as bool? ?? true,
  confirmBeforeCommand: json['confirmBeforeCommand'] as bool? ?? false,
  hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
  soundEnabled: json['soundEnabled'] as bool? ?? false,
  options:
      (json['options'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$DashboardWidgetConfigToJson(
  _DashboardWidgetConfig instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'order': instance.order,
  'label': instance.label,
  'icon': instance.icon,
  'color': instance.color,
  'x': instance.x,
  'y': instance.y,
  'width': instance.width,
  'height': instance.height,
  'commandTemplate': instance.commandTemplate,
  'releaseCommandTemplate': instance.releaseCommandTemplate,
  'stopCommandTemplate': instance.stopCommandTemplate,
  'commandFormat': instance.commandFormat,
  'dataBinding': instance.dataBinding,
  'unit': instance.unit,
  'minValue': instance.minValue,
  'maxValue': instance.maxValue,
  'initialValue': instance.initialValue,
  'step': instance.step,
  'deadZone': instance.deadZone,
  'phoneSensorSource': instance.phoneSensorSource,
  'sensitivity': instance.sensitivity,
  'invertX': instance.invertX,
  'invertY': instance.invertY,
  'voiceCommandMappings': instance.voiceCommandMappings,
  'rateLimitMs': instance.rateLimitMs,
  'repeatIntervalMs': instance.repeatIntervalMs,
  'momentary': instance.momentary,
  'confirmBeforeCommand': instance.confirmBeforeCommand,
  'hapticsEnabled': instance.hapticsEnabled,
  'soundEnabled': instance.soundEnabled,
  'options': instance.options,
};

_DashboardPage _$DashboardPageFromJson(Map<String, dynamic> json) =>
    _DashboardPage(
      id: json['id'] as String,
      name: json['name'] as String,
      widgets:
          (json['widgets'] as List<dynamic>?)
              ?.map(
                (e) =>
                    DashboardWidgetConfig.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <DashboardWidgetConfig>[],
    );

Map<String, dynamic> _$DashboardPageToJson(_DashboardPage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'widgets': instance.widgets,
    };

_DashboardLayout _$DashboardLayoutFromJson(Map<String, dynamic> json) =>
    _DashboardLayout(
      widgets:
          (json['widgets'] as List<dynamic>?)
              ?.map(
                (e) =>
                    DashboardWidgetConfig.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <DashboardWidgetConfig>[],
      pages:
          (json['pages'] as List<dynamic>?)
              ?.map((e) => DashboardPage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DashboardPage>[],
      activePageId: json['activePageId'] as String? ?? '',
      locked: json['locked'] as bool? ?? false,
    );

Map<String, dynamic> _$DashboardLayoutToJson(_DashboardLayout instance) =>
    <String, dynamic>{
      'widgets': instance.widgets,
      'pages': instance.pages,
      'activePageId': instance.activePageId,
      'locked': instance.locked,
    };
