import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_layout.freezed.dart';
part 'dashboard_layout.g.dart';

@freezed
abstract class DashboardWidgetConfig with _$DashboardWidgetConfig {
  const factory DashboardWidgetConfig({
    required String id,
    required String type,
    @Default(0) int order,
    @Default('') String label,
    @Default('tune') String icon,
    @Default(0xff00bcd4) int color,
    @Default(0) int x,
    @Default(0) int y,
    @Default(1) int width,
    @Default(1) int height,
    @Default('') String commandTemplate,
    @Default('') String releaseCommandTemplate,
    @Default('') String stopCommandTemplate,
    @Default('template') String commandFormat,
    @Default('') String dataBinding,
    @Default('') String unit,
    @Default(0) double minValue,
    @Default(100) double maxValue,
    @Default(0) double initialValue,
    @Default(1) double step,
    @Default(0.12) double deadZone,
    @Default('tilt') String phoneSensorSource,
    @Default(1) double sensitivity,
    @Default(false) bool invertX,
    @Default(false) bool invertY,
    @Default(<String, String>{}) Map<String, String> voiceCommandMappings,
    @Default(100) int rateLimitMs,
    @Default(150) int repeatIntervalMs,
    @Default(true) bool momentary,
    @Default(false) bool confirmBeforeCommand,
    @Default(true) bool hapticsEnabled,
    @Default(false) bool soundEnabled,
    @Default(<String>[]) List<String> options,
  }) = _DashboardWidgetConfig;

  factory DashboardWidgetConfig.fromJson(Map<String, dynamic> json) =>
      _$DashboardWidgetConfigFromJson(json);
}

@freezed
abstract class DashboardPage with _$DashboardPage {
  const factory DashboardPage({
    required String id,
    required String name,
    @Default(<DashboardWidgetConfig>[]) List<DashboardWidgetConfig> widgets,
  }) = _DashboardPage;

  factory DashboardPage.fromJson(Map<String, dynamic> json) =>
      _$DashboardPageFromJson(json);
}

@freezed
abstract class DashboardLayout with _$DashboardLayout {
  const factory DashboardLayout({
    @Default(<DashboardWidgetConfig>[]) List<DashboardWidgetConfig> widgets,
    @Default(<DashboardPage>[]) List<DashboardPage> pages,
    @Default('') String activePageId,
    @Default(false) bool locked,
  }) = _DashboardLayout;

  factory DashboardLayout.fromJson(Map<String, dynamic> json) =>
      _$DashboardLayoutFromJson(json);
}
