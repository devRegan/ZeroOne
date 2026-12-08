import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/app_logger.dart';

final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

final class AppSettings {
  const AppSettings({
    this.languageCode = 'system',
    this.defaultBaudRate = 115200,
    this.autoReconnect = true,
    this.hapticsEnabled = true,
    this.keepScreenOn = false,
    this.retentionDays = 30,
    this.unitSystem = 'metric',
    this.stopOnDisconnect = false,
    this.stopOnPause = false,
    this.stopCommand = 'STOP\n',
    this.heartbeatEnabled = false,
    this.heartbeatPayload = 'PING\n',
    this.heartbeatIntervalSeconds = 1,
    this.anonymousLoggingEnabled = false,
  });

  final String languageCode;
  final int defaultBaudRate;
  final bool autoReconnect;
  final bool hapticsEnabled;
  final bool keepScreenOn;
  final int retentionDays;
  final String unitSystem;
  final bool stopOnDisconnect;
  final bool stopOnPause;
  final String stopCommand;
  final bool heartbeatEnabled;
  final String heartbeatPayload;
  final int heartbeatIntervalSeconds;
  final bool anonymousLoggingEnabled;

  AppSettings copyWith({
    String? languageCode,
    int? defaultBaudRate,
    bool? autoReconnect,
    bool? hapticsEnabled,
    bool? keepScreenOn,
    int? retentionDays,
    String? unitSystem,
    bool? stopOnDisconnect,
    bool? stopOnPause,
    String? stopCommand,
    bool? heartbeatEnabled,
    String? heartbeatPayload,
    int? heartbeatIntervalSeconds,
    bool? anonymousLoggingEnabled,
  }) => AppSettings(
    languageCode: languageCode ?? this.languageCode,
    defaultBaudRate: defaultBaudRate ?? this.defaultBaudRate,
    autoReconnect: autoReconnect ?? this.autoReconnect,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    retentionDays: retentionDays ?? this.retentionDays,
    unitSystem: unitSystem ?? this.unitSystem,
    stopOnDisconnect: stopOnDisconnect ?? this.stopOnDisconnect,
    stopOnPause: stopOnPause ?? this.stopOnPause,
    stopCommand: stopCommand ?? this.stopCommand,
    heartbeatEnabled: heartbeatEnabled ?? this.heartbeatEnabled,
    heartbeatPayload: heartbeatPayload ?? this.heartbeatPayload,
    heartbeatIntervalSeconds:
        heartbeatIntervalSeconds ?? this.heartbeatIntervalSeconds,
    anonymousLoggingEnabled:
        anonymousLoggingEnabled ?? this.anonymousLoggingEnabled,
  );

  Map<String, Object?> toJson() => {
    'languageCode': languageCode,
    'defaultBaudRate': defaultBaudRate,
    'autoReconnect': autoReconnect,
    'hapticsEnabled': hapticsEnabled,
    'keepScreenOn': keepScreenOn,
    'retentionDays': retentionDays,
    'unitSystem': unitSystem,
    'stopOnDisconnect': stopOnDisconnect,
    'stopOnPause': stopOnPause,
    'stopCommand': stopCommand,
    'heartbeatEnabled': heartbeatEnabled,
    'heartbeatPayload': heartbeatPayload,
    'heartbeatIntervalSeconds': heartbeatIntervalSeconds,
    'anonymousLoggingEnabled': anonymousLoggingEnabled,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    languageCode: json['languageCode'] as String? ?? 'system',
    defaultBaudRate: (json['defaultBaudRate'] as num?)?.toInt() ?? 115200,
    autoReconnect: json['autoReconnect'] as bool? ?? true,
    hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
    keepScreenOn: json['keepScreenOn'] as bool? ?? false,
    retentionDays: (json['retentionDays'] as num?)?.toInt() ?? 30,
    unitSystem: json['unitSystem'] as String? ?? 'metric',
    stopOnDisconnect: json['stopOnDisconnect'] as bool? ?? false,
    stopOnPause: json['stopOnPause'] as bool? ?? false,
    stopCommand: json['stopCommand'] as String? ?? 'STOP\n',
    heartbeatEnabled: json['heartbeatEnabled'] as bool? ?? false,
    heartbeatPayload: json['heartbeatPayload'] as String? ?? 'PING\n',
    heartbeatIntervalSeconds:
        (json['heartbeatIntervalSeconds'] as num?)?.toInt() ?? 1,
    anonymousLoggingEnabled: json['anonymousLoggingEnabled'] as bool? ?? false,
  );
}

class AppSettingsController extends AsyncNotifier<AppSettings> {
  static const _prefix = 'app_settings.';
  static const _defaults = AppSettings();

  @override
  Future<AppSettings> build() async {
    final preferences = await SharedPreferences.getInstance();
    return AppSettings(
      languageCode:
          preferences.getString('${_prefix}language') ?? _defaults.languageCode,
      defaultBaudRate:
          preferences.getInt('${_prefix}baud_rate') ??
          _defaults.defaultBaudRate,
      autoReconnect:
          preferences.getBool('${_prefix}auto_reconnect') ??
          _defaults.autoReconnect,
      hapticsEnabled:
          preferences.getBool('${_prefix}haptics') ?? _defaults.hapticsEnabled,
      keepScreenOn:
          preferences.getBool('${_prefix}keep_screen_on') ??
          _defaults.keepScreenOn,
      retentionDays:
          preferences.getInt('${_prefix}retention_days') ??
          _defaults.retentionDays,
      unitSystem:
          preferences.getString('${_prefix}unit_system') ??
          _defaults.unitSystem,
      stopOnDisconnect:
          preferences.getBool('${_prefix}stop_on_disconnect') ??
          _defaults.stopOnDisconnect,
      stopOnPause:
          preferences.getBool('${_prefix}stop_on_pause') ??
          _defaults.stopOnPause,
      stopCommand:
          preferences.getString('${_prefix}stop_command') ??
          _defaults.stopCommand,
      heartbeatEnabled:
          preferences.getBool('${_prefix}heartbeat_enabled') ??
          _defaults.heartbeatEnabled,
      heartbeatPayload:
          preferences.getString('${_prefix}heartbeat_payload') ??
          _defaults.heartbeatPayload,
      heartbeatIntervalSeconds:
          preferences.getInt('${_prefix}heartbeat_interval') ??
          _defaults.heartbeatIntervalSeconds,
      anonymousLoggingEnabled:
          preferences.getBool('${_prefix}anonymous_logging') ??
          _defaults.anonymousLoggingEnabled,
    );
  }

  Future<void> save(AppSettings settings) async {
    if (settings.defaultBaudRate <= 0 ||
        !const {0, 7, 30, 90}.contains(settings.retentionDays) ||
        !const {'system', 'en'}.contains(settings.languageCode) ||
        !const {'metric', 'imperial'}.contains(settings.unitSystem) ||
        settings.heartbeatIntervalSeconds < 1 ||
        settings.heartbeatIntervalSeconds > 10 ||
        settings.stopCommand.isEmpty ||
        (settings.heartbeatEnabled && settings.heartbeatPayload.isEmpty)) {
      throw ArgumentError('One or more app settings have invalid values.');
    }
    final previous = switch (state) {
      AsyncData<AppSettings>(:final value) => value,
      _ => _defaults,
    };
    state = AsyncData(settings);
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await Future.wait([
        preferences.setString('${_prefix}language', settings.languageCode),
        preferences.setInt('${_prefix}baud_rate', settings.defaultBaudRate),
        preferences.setBool('${_prefix}auto_reconnect', settings.autoReconnect),
        preferences.setBool('${_prefix}haptics', settings.hapticsEnabled),
        preferences.setBool('${_prefix}keep_screen_on', settings.keepScreenOn),
        preferences.setInt('${_prefix}retention_days', settings.retentionDays),
        preferences.setString('${_prefix}unit_system', settings.unitSystem),
        preferences.setBool(
          '${_prefix}stop_on_disconnect',
          settings.stopOnDisconnect,
        ),
        preferences.setBool('${_prefix}stop_on_pause', settings.stopOnPause),
        preferences.setString('${_prefix}stop_command', settings.stopCommand),
        preferences.setBool(
          '${_prefix}heartbeat_enabled',
          settings.heartbeatEnabled,
        ),
        preferences.setString(
          '${_prefix}heartbeat_payload',
          settings.heartbeatPayload,
        ),
        preferences.setInt(
          '${_prefix}heartbeat_interval',
          settings.heartbeatIntervalSeconds,
        ),
        preferences.setBool(
          '${_prefix}anonymous_logging',
          settings.anonymousLoggingEnabled,
        ),
      ]);
      if (saved.any((success) => !success)) {
        throw StateError('One or more app settings could not be saved.');
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save app settings.',
        error: error,
        stackTrace: stackTrace,
      );
      state = AsyncData(previous);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
