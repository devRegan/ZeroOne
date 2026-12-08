// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_layout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardWidgetConfig {

 String get id; String get type; int get order; String get label; String get icon; int get color; int get x; int get y; int get width; int get height; String get commandTemplate; String get releaseCommandTemplate; String get stopCommandTemplate; String get commandFormat; String get dataBinding; String get unit; double get minValue; double get maxValue; double get initialValue; double get step; double get deadZone; String get phoneSensorSource; double get sensitivity; bool get invertX; bool get invertY; Map<String, String> get voiceCommandMappings; int get rateLimitMs; int get repeatIntervalMs; bool get momentary; bool get confirmBeforeCommand; bool get hapticsEnabled; bool get soundEnabled; List<String> get options;
/// Create a copy of DashboardWidgetConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardWidgetConfigCopyWith<DashboardWidgetConfig> get copyWith => _$DashboardWidgetConfigCopyWithImpl<DashboardWidgetConfig>(this as DashboardWidgetConfig, _$identity);

  /// Serializes this DashboardWidgetConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardWidgetConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardWidgetConfig&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.commandTemplate, _this.commandTemplate) || other.commandTemplate == _this.commandTemplate)&&(identical(other.releaseCommandTemplate, _this.releaseCommandTemplate) || other.releaseCommandTemplate == _this.releaseCommandTemplate)&&(identical(other.stopCommandTemplate, _this.stopCommandTemplate) || other.stopCommandTemplate == _this.stopCommandTemplate)&&(identical(other.commandFormat, _this.commandFormat) || other.commandFormat == _this.commandFormat)&&(identical(other.dataBinding, _this.dataBinding) || other.dataBinding == _this.dataBinding)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.minValue, _this.minValue) || other.minValue == _this.minValue)&&(identical(other.maxValue, _this.maxValue) || other.maxValue == _this.maxValue)&&(identical(other.initialValue, _this.initialValue) || other.initialValue == _this.initialValue)&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.deadZone, _this.deadZone) || other.deadZone == _this.deadZone)&&(identical(other.phoneSensorSource, _this.phoneSensorSource) || other.phoneSensorSource == _this.phoneSensorSource)&&(identical(other.sensitivity, _this.sensitivity) || other.sensitivity == _this.sensitivity)&&(identical(other.invertX, _this.invertX) || other.invertX == _this.invertX)&&(identical(other.invertY, _this.invertY) || other.invertY == _this.invertY)&&const DeepCollectionEquality().equals(other.voiceCommandMappings, _this.voiceCommandMappings)&&(identical(other.rateLimitMs, _this.rateLimitMs) || other.rateLimitMs == _this.rateLimitMs)&&(identical(other.repeatIntervalMs, _this.repeatIntervalMs) || other.repeatIntervalMs == _this.repeatIntervalMs)&&(identical(other.momentary, _this.momentary) || other.momentary == _this.momentary)&&(identical(other.confirmBeforeCommand, _this.confirmBeforeCommand) || other.confirmBeforeCommand == _this.confirmBeforeCommand)&&(identical(other.hapticsEnabled, _this.hapticsEnabled) || other.hapticsEnabled == _this.hapticsEnabled)&&(identical(other.soundEnabled, _this.soundEnabled) || other.soundEnabled == _this.soundEnabled)&&const DeepCollectionEquality().equals(other.options, _this.options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardWidgetConfig;
  return Object.hashAll([runtimeType,_this.id,_this.type,_this.order,_this.label,_this.icon,_this.color,_this.x,_this.y,_this.width,_this.height,_this.commandTemplate,_this.releaseCommandTemplate,_this.stopCommandTemplate,_this.commandFormat,_this.dataBinding,_this.unit,_this.minValue,_this.maxValue,_this.initialValue,_this.step,_this.deadZone,_this.phoneSensorSource,_this.sensitivity,_this.invertX,_this.invertY,const DeepCollectionEquality().hash(_this.voiceCommandMappings),_this.rateLimitMs,_this.repeatIntervalMs,_this.momentary,_this.confirmBeforeCommand,_this.hapticsEnabled,_this.soundEnabled,const DeepCollectionEquality().hash(_this.options)]);
}

@override
String toString() {
  final _this = this as DashboardWidgetConfig;
  return 'DashboardWidgetConfig(id: ${_this.id}, type: ${_this.type}, order: ${_this.order}, label: ${_this.label}, icon: ${_this.icon}, color: ${_this.color}, x: ${_this.x}, y: ${_this.y}, width: ${_this.width}, height: ${_this.height}, commandTemplate: ${_this.commandTemplate}, releaseCommandTemplate: ${_this.releaseCommandTemplate}, stopCommandTemplate: ${_this.stopCommandTemplate}, commandFormat: ${_this.commandFormat}, dataBinding: ${_this.dataBinding}, unit: ${_this.unit}, minValue: ${_this.minValue}, maxValue: ${_this.maxValue}, initialValue: ${_this.initialValue}, step: ${_this.step}, deadZone: ${_this.deadZone}, phoneSensorSource: ${_this.phoneSensorSource}, sensitivity: ${_this.sensitivity}, invertX: ${_this.invertX}, invertY: ${_this.invertY}, voiceCommandMappings: ${_this.voiceCommandMappings}, rateLimitMs: ${_this.rateLimitMs}, repeatIntervalMs: ${_this.repeatIntervalMs}, momentary: ${_this.momentary}, confirmBeforeCommand: ${_this.confirmBeforeCommand}, hapticsEnabled: ${_this.hapticsEnabled}, soundEnabled: ${_this.soundEnabled}, options: ${_this.options})';
}


}

/// @nodoc
abstract mixin class $DashboardWidgetConfigCopyWith<$Res>  {
  factory $DashboardWidgetConfigCopyWith(DashboardWidgetConfig value, $Res Function(DashboardWidgetConfig) _then) = _$DashboardWidgetConfigCopyWithImpl;
@useResult
$Res call({
 String id, String type, int order, String label, String icon, int color, int x, int y, int width, int height, String commandTemplate, String releaseCommandTemplate, String stopCommandTemplate, String commandFormat, String dataBinding, String unit, double minValue, double maxValue, double initialValue, double step, double deadZone, String phoneSensorSource, double sensitivity, bool invertX, bool invertY, Map<String, String> voiceCommandMappings, int rateLimitMs, int repeatIntervalMs, bool momentary, bool confirmBeforeCommand, bool hapticsEnabled, bool soundEnabled, List<String> options
});




}
/// @nodoc
class _$DashboardWidgetConfigCopyWithImpl<$Res>
    implements $DashboardWidgetConfigCopyWith<$Res> {
  _$DashboardWidgetConfigCopyWithImpl(this._self, this._then);

  final DashboardWidgetConfig _self;
  final $Res Function(DashboardWidgetConfig) _then;

/// Create a copy of DashboardWidgetConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? order = null,Object? label = null,Object? icon = null,Object? color = null,Object? x = null,Object? y = null,Object? width = null,Object? height = null,Object? commandTemplate = null,Object? releaseCommandTemplate = null,Object? stopCommandTemplate = null,Object? commandFormat = null,Object? dataBinding = null,Object? unit = null,Object? minValue = null,Object? maxValue = null,Object? initialValue = null,Object? step = null,Object? deadZone = null,Object? phoneSensorSource = null,Object? sensitivity = null,Object? invertX = null,Object? invertY = null,Object? voiceCommandMappings = null,Object? rateLimitMs = null,Object? repeatIntervalMs = null,Object? momentary = null,Object? confirmBeforeCommand = null,Object? hapticsEnabled = null,Object? soundEnabled = null,Object? options = null,}) {
  return _then(DashboardWidgetConfig(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as int,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,commandTemplate: null == commandTemplate ? _self.commandTemplate : commandTemplate // ignore: cast_nullable_to_non_nullable
as String,releaseCommandTemplate: null == releaseCommandTemplate ? _self.releaseCommandTemplate : releaseCommandTemplate // ignore: cast_nullable_to_non_nullable
as String,stopCommandTemplate: null == stopCommandTemplate ? _self.stopCommandTemplate : stopCommandTemplate // ignore: cast_nullable_to_non_nullable
as String,commandFormat: null == commandFormat ? _self.commandFormat : commandFormat // ignore: cast_nullable_to_non_nullable
as String,dataBinding: null == dataBinding ? _self.dataBinding : dataBinding // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,minValue: null == minValue ? _self.minValue : minValue // ignore: cast_nullable_to_non_nullable
as double,maxValue: null == maxValue ? _self.maxValue : maxValue // ignore: cast_nullable_to_non_nullable
as double,initialValue: null == initialValue ? _self.initialValue : initialValue // ignore: cast_nullable_to_non_nullable
as double,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as double,deadZone: null == deadZone ? _self.deadZone : deadZone // ignore: cast_nullable_to_non_nullable
as double,phoneSensorSource: null == phoneSensorSource ? _self.phoneSensorSource : phoneSensorSource // ignore: cast_nullable_to_non_nullable
as String,sensitivity: null == sensitivity ? _self.sensitivity : sensitivity // ignore: cast_nullable_to_non_nullable
as double,invertX: null == invertX ? _self.invertX : invertX // ignore: cast_nullable_to_non_nullable
as bool,invertY: null == invertY ? _self.invertY : invertY // ignore: cast_nullable_to_non_nullable
as bool,voiceCommandMappings: null == voiceCommandMappings ? _self.voiceCommandMappings : voiceCommandMappings // ignore: cast_nullable_to_non_nullable
as Map<String, String>,rateLimitMs: null == rateLimitMs ? _self.rateLimitMs : rateLimitMs // ignore: cast_nullable_to_non_nullable
as int,repeatIntervalMs: null == repeatIntervalMs ? _self.repeatIntervalMs : repeatIntervalMs // ignore: cast_nullable_to_non_nullable
as int,momentary: null == momentary ? _self.momentary : momentary // ignore: cast_nullable_to_non_nullable
as bool,confirmBeforeCommand: null == confirmBeforeCommand ? _self.confirmBeforeCommand : confirmBeforeCommand // ignore: cast_nullable_to_non_nullable
as bool,hapticsEnabled: null == hapticsEnabled ? _self.hapticsEnabled : hapticsEnabled // ignore: cast_nullable_to_non_nullable
as bool,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardWidgetConfig].
extension DashboardWidgetConfigPatterns on DashboardWidgetConfig {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardWidgetConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardWidgetConfig() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardWidgetConfig value)  $default,){
final _that = this;
switch (_that) {
case _DashboardWidgetConfig():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardWidgetConfig value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardWidgetConfig() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  int order,  String label,  String icon,  int color,  int x,  int y,  int width,  int height,  String commandTemplate,  String releaseCommandTemplate,  String stopCommandTemplate,  String commandFormat,  String dataBinding,  String unit,  double minValue,  double maxValue,  double initialValue,  double step,  double deadZone,  String phoneSensorSource,  double sensitivity,  bool invertX,  bool invertY,  Map<String, String> voiceCommandMappings,  int rateLimitMs,  int repeatIntervalMs,  bool momentary,  bool confirmBeforeCommand,  bool hapticsEnabled,  bool soundEnabled,  List<String> options)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardWidgetConfig() when $default != null:
return $default(_that.id,_that.type,_that.order,_that.label,_that.icon,_that.color,_that.x,_that.y,_that.width,_that.height,_that.commandTemplate,_that.releaseCommandTemplate,_that.stopCommandTemplate,_that.commandFormat,_that.dataBinding,_that.unit,_that.minValue,_that.maxValue,_that.initialValue,_that.step,_that.deadZone,_that.phoneSensorSource,_that.sensitivity,_that.invertX,_that.invertY,_that.voiceCommandMappings,_that.rateLimitMs,_that.repeatIntervalMs,_that.momentary,_that.confirmBeforeCommand,_that.hapticsEnabled,_that.soundEnabled,_that.options);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  int order,  String label,  String icon,  int color,  int x,  int y,  int width,  int height,  String commandTemplate,  String releaseCommandTemplate,  String stopCommandTemplate,  String commandFormat,  String dataBinding,  String unit,  double minValue,  double maxValue,  double initialValue,  double step,  double deadZone,  String phoneSensorSource,  double sensitivity,  bool invertX,  bool invertY,  Map<String, String> voiceCommandMappings,  int rateLimitMs,  int repeatIntervalMs,  bool momentary,  bool confirmBeforeCommand,  bool hapticsEnabled,  bool soundEnabled,  List<String> options)  $default,) {final _that = this;
switch (_that) {
case _DashboardWidgetConfig():
return $default(_that.id,_that.type,_that.order,_that.label,_that.icon,_that.color,_that.x,_that.y,_that.width,_that.height,_that.commandTemplate,_that.releaseCommandTemplate,_that.stopCommandTemplate,_that.commandFormat,_that.dataBinding,_that.unit,_that.minValue,_that.maxValue,_that.initialValue,_that.step,_that.deadZone,_that.phoneSensorSource,_that.sensitivity,_that.invertX,_that.invertY,_that.voiceCommandMappings,_that.rateLimitMs,_that.repeatIntervalMs,_that.momentary,_that.confirmBeforeCommand,_that.hapticsEnabled,_that.soundEnabled,_that.options);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  int order,  String label,  String icon,  int color,  int x,  int y,  int width,  int height,  String commandTemplate,  String releaseCommandTemplate,  String stopCommandTemplate,  String commandFormat,  String dataBinding,  String unit,  double minValue,  double maxValue,  double initialValue,  double step,  double deadZone,  String phoneSensorSource,  double sensitivity,  bool invertX,  bool invertY,  Map<String, String> voiceCommandMappings,  int rateLimitMs,  int repeatIntervalMs,  bool momentary,  bool confirmBeforeCommand,  bool hapticsEnabled,  bool soundEnabled,  List<String> options)?  $default,) {final _that = this;
switch (_that) {
case _DashboardWidgetConfig() when $default != null:
return $default(_that.id,_that.type,_that.order,_that.label,_that.icon,_that.color,_that.x,_that.y,_that.width,_that.height,_that.commandTemplate,_that.releaseCommandTemplate,_that.stopCommandTemplate,_that.commandFormat,_that.dataBinding,_that.unit,_that.minValue,_that.maxValue,_that.initialValue,_that.step,_that.deadZone,_that.phoneSensorSource,_that.sensitivity,_that.invertX,_that.invertY,_that.voiceCommandMappings,_that.rateLimitMs,_that.repeatIntervalMs,_that.momentary,_that.confirmBeforeCommand,_that.hapticsEnabled,_that.soundEnabled,_that.options);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardWidgetConfig implements DashboardWidgetConfig {
  const _DashboardWidgetConfig({required this.id, required this.type, this.order = 0, this.label = '', this.icon = 'tune', this.color = 0xff00bcd4, this.x = 0, this.y = 0, this.width = 1, this.height = 1, this.commandTemplate = '', this.releaseCommandTemplate = '', this.stopCommandTemplate = '', this.commandFormat = 'template', this.dataBinding = '', this.unit = '', this.minValue = 0, this.maxValue = 100, this.initialValue = 0, this.step = 1, this.deadZone = 0.12, this.phoneSensorSource = 'tilt', this.sensitivity = 1, this.invertX = false, this.invertY = false,  Map<String, String> voiceCommandMappings = const <String, String>{}, this.rateLimitMs = 100, this.repeatIntervalMs = 150, this.momentary = true, this.confirmBeforeCommand = false, this.hapticsEnabled = true, this.soundEnabled = false,  List<String> options = const <String>[]}): _voiceCommandMappings = voiceCommandMappings,_options = options;
  factory _DashboardWidgetConfig.fromJson(Map<String, dynamic> json) => _$DashboardWidgetConfigFromJson(json);

@override final  String id;
@override final  String type;
@override@JsonKey() final  int order;
@override@JsonKey() final  String label;
@override@JsonKey() final  String icon;
@override@JsonKey() final  int color;
@override@JsonKey() final  int x;
@override@JsonKey() final  int y;
@override@JsonKey() final  int width;
@override@JsonKey() final  int height;
@override@JsonKey() final  String commandTemplate;
@override@JsonKey() final  String releaseCommandTemplate;
@override@JsonKey() final  String stopCommandTemplate;
@override@JsonKey() final  String commandFormat;
@override@JsonKey() final  String dataBinding;
@override@JsonKey() final  String unit;
@override@JsonKey() final  double minValue;
@override@JsonKey() final  double maxValue;
@override@JsonKey() final  double initialValue;
@override@JsonKey() final  double step;
@override@JsonKey() final  double deadZone;
@override@JsonKey() final  String phoneSensorSource;
@override@JsonKey() final  double sensitivity;
@override@JsonKey() final  bool invertX;
@override@JsonKey() final  bool invertY;
 final  Map<String, String> _voiceCommandMappings;
@override@JsonKey() Map<String, String> get voiceCommandMappings {
  if (_voiceCommandMappings is EqualUnmodifiableMapView) return _voiceCommandMappings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_voiceCommandMappings);
}

@override@JsonKey() final  int rateLimitMs;
@override@JsonKey() final  int repeatIntervalMs;
@override@JsonKey() final  bool momentary;
@override@JsonKey() final  bool confirmBeforeCommand;
@override@JsonKey() final  bool hapticsEnabled;
@override@JsonKey() final  bool soundEnabled;
 final  List<String> _options;
@override@JsonKey() List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}


/// Create a copy of DashboardWidgetConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardWidgetConfigCopyWith<_DashboardWidgetConfig> get copyWith => __$DashboardWidgetConfigCopyWithImpl<_DashboardWidgetConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardWidgetConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardWidgetConfig&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.order, order) || other.order == order)&&(identical(other.label, label) || other.label == label)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.commandTemplate, commandTemplate) || other.commandTemplate == commandTemplate)&&(identical(other.releaseCommandTemplate, releaseCommandTemplate) || other.releaseCommandTemplate == releaseCommandTemplate)&&(identical(other.stopCommandTemplate, stopCommandTemplate) || other.stopCommandTemplate == stopCommandTemplate)&&(identical(other.commandFormat, commandFormat) || other.commandFormat == commandFormat)&&(identical(other.dataBinding, dataBinding) || other.dataBinding == dataBinding)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.minValue, minValue) || other.minValue == minValue)&&(identical(other.maxValue, maxValue) || other.maxValue == maxValue)&&(identical(other.initialValue, initialValue) || other.initialValue == initialValue)&&(identical(other.step, step) || other.step == step)&&(identical(other.deadZone, deadZone) || other.deadZone == deadZone)&&(identical(other.phoneSensorSource, phoneSensorSource) || other.phoneSensorSource == phoneSensorSource)&&(identical(other.sensitivity, sensitivity) || other.sensitivity == sensitivity)&&(identical(other.invertX, invertX) || other.invertX == invertX)&&(identical(other.invertY, invertY) || other.invertY == invertY)&&const DeepCollectionEquality().equals(other.voiceCommandMappings, _voiceCommandMappings)&&(identical(other.rateLimitMs, rateLimitMs) || other.rateLimitMs == rateLimitMs)&&(identical(other.repeatIntervalMs, repeatIntervalMs) || other.repeatIntervalMs == repeatIntervalMs)&&(identical(other.momentary, momentary) || other.momentary == momentary)&&(identical(other.confirmBeforeCommand, confirmBeforeCommand) || other.confirmBeforeCommand == confirmBeforeCommand)&&(identical(other.hapticsEnabled, hapticsEnabled) || other.hapticsEnabled == hapticsEnabled)&&(identical(other.soundEnabled, soundEnabled) || other.soundEnabled == soundEnabled)&&const DeepCollectionEquality().equals(other.options, _options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,type,order,label,icon,color,x,y,width,height,commandTemplate,releaseCommandTemplate,stopCommandTemplate,commandFormat,dataBinding,unit,minValue,maxValue,initialValue,step,deadZone,phoneSensorSource,sensitivity,invertX,invertY,const DeepCollectionEquality().hash(_voiceCommandMappings),rateLimitMs,repeatIntervalMs,momentary,confirmBeforeCommand,hapticsEnabled,soundEnabled,const DeepCollectionEquality().hash(_options)]);
}

@override
String toString() {
    return 'DashboardWidgetConfig(id: $id, type: $type, order: $order, label: $label, icon: $icon, color: $color, x: $x, y: $y, width: $width, height: $height, commandTemplate: $commandTemplate, releaseCommandTemplate: $releaseCommandTemplate, stopCommandTemplate: $stopCommandTemplate, commandFormat: $commandFormat, dataBinding: $dataBinding, unit: $unit, minValue: $minValue, maxValue: $maxValue, initialValue: $initialValue, step: $step, deadZone: $deadZone, phoneSensorSource: $phoneSensorSource, sensitivity: $sensitivity, invertX: $invertX, invertY: $invertY, voiceCommandMappings: $voiceCommandMappings, rateLimitMs: $rateLimitMs, repeatIntervalMs: $repeatIntervalMs, momentary: $momentary, confirmBeforeCommand: $confirmBeforeCommand, hapticsEnabled: $hapticsEnabled, soundEnabled: $soundEnabled, options: $options)';
}


}

/// @nodoc
abstract mixin class _$DashboardWidgetConfigCopyWith<$Res> implements $DashboardWidgetConfigCopyWith<$Res> {
  factory _$DashboardWidgetConfigCopyWith(_DashboardWidgetConfig value, $Res Function(_DashboardWidgetConfig) _then) = __$DashboardWidgetConfigCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, int order, String label, String icon, int color, int x, int y, int width, int height, String commandTemplate, String releaseCommandTemplate, String stopCommandTemplate, String commandFormat, String dataBinding, String unit, double minValue, double maxValue, double initialValue, double step, double deadZone, String phoneSensorSource, double sensitivity, bool invertX, bool invertY, Map<String, String> voiceCommandMappings, int rateLimitMs, int repeatIntervalMs, bool momentary, bool confirmBeforeCommand, bool hapticsEnabled, bool soundEnabled, List<String> options
});




}
/// @nodoc
class __$DashboardWidgetConfigCopyWithImpl<$Res>
    implements _$DashboardWidgetConfigCopyWith<$Res> {
  __$DashboardWidgetConfigCopyWithImpl(this._self, this._then);

  final _DashboardWidgetConfig _self;
  final $Res Function(_DashboardWidgetConfig) _then;

/// Create a copy of DashboardWidgetConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? order = null,Object? label = null,Object? icon = null,Object? color = null,Object? x = null,Object? y = null,Object? width = null,Object? height = null,Object? commandTemplate = null,Object? releaseCommandTemplate = null,Object? stopCommandTemplate = null,Object? commandFormat = null,Object? dataBinding = null,Object? unit = null,Object? minValue = null,Object? maxValue = null,Object? initialValue = null,Object? step = null,Object? deadZone = null,Object? phoneSensorSource = null,Object? sensitivity = null,Object? invertX = null,Object? invertY = null,Object? voiceCommandMappings = null,Object? rateLimitMs = null,Object? repeatIntervalMs = null,Object? momentary = null,Object? confirmBeforeCommand = null,Object? hapticsEnabled = null,Object? soundEnabled = null,Object? options = null,}) {
  return _then(_DashboardWidgetConfig(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,x: null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as int,y: null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,commandTemplate: null == commandTemplate ? _self.commandTemplate : commandTemplate // ignore: cast_nullable_to_non_nullable
as String,releaseCommandTemplate: null == releaseCommandTemplate ? _self.releaseCommandTemplate : releaseCommandTemplate // ignore: cast_nullable_to_non_nullable
as String,stopCommandTemplate: null == stopCommandTemplate ? _self.stopCommandTemplate : stopCommandTemplate // ignore: cast_nullable_to_non_nullable
as String,commandFormat: null == commandFormat ? _self.commandFormat : commandFormat // ignore: cast_nullable_to_non_nullable
as String,dataBinding: null == dataBinding ? _self.dataBinding : dataBinding // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,minValue: null == minValue ? _self.minValue : minValue // ignore: cast_nullable_to_non_nullable
as double,maxValue: null == maxValue ? _self.maxValue : maxValue // ignore: cast_nullable_to_non_nullable
as double,initialValue: null == initialValue ? _self.initialValue : initialValue // ignore: cast_nullable_to_non_nullable
as double,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as double,deadZone: null == deadZone ? _self.deadZone : deadZone // ignore: cast_nullable_to_non_nullable
as double,phoneSensorSource: null == phoneSensorSource ? _self.phoneSensorSource : phoneSensorSource // ignore: cast_nullable_to_non_nullable
as String,sensitivity: null == sensitivity ? _self.sensitivity : sensitivity // ignore: cast_nullable_to_non_nullable
as double,invertX: null == invertX ? _self.invertX : invertX // ignore: cast_nullable_to_non_nullable
as bool,invertY: null == invertY ? _self.invertY : invertY // ignore: cast_nullable_to_non_nullable
as bool,voiceCommandMappings: null == voiceCommandMappings ? _self._voiceCommandMappings : voiceCommandMappings // ignore: cast_nullable_to_non_nullable
as Map<String, String>,rateLimitMs: null == rateLimitMs ? _self.rateLimitMs : rateLimitMs // ignore: cast_nullable_to_non_nullable
as int,repeatIntervalMs: null == repeatIntervalMs ? _self.repeatIntervalMs : repeatIntervalMs // ignore: cast_nullable_to_non_nullable
as int,momentary: null == momentary ? _self.momentary : momentary // ignore: cast_nullable_to_non_nullable
as bool,confirmBeforeCommand: null == confirmBeforeCommand ? _self.confirmBeforeCommand : confirmBeforeCommand // ignore: cast_nullable_to_non_nullable
as bool,hapticsEnabled: null == hapticsEnabled ? _self.hapticsEnabled : hapticsEnabled // ignore: cast_nullable_to_non_nullable
as bool,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$DashboardPage {

 String get id; String get name; List<DashboardWidgetConfig> get widgets;
/// Create a copy of DashboardPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardPageCopyWith<DashboardPage> get copyWith => _$DashboardPageCopyWithImpl<DashboardPage>(this as DashboardPage, _$identity);

  /// Serializes this DashboardPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardPage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.widgets, _this.widgets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardPage;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.widgets));
}

@override
String toString() {
  final _this = this as DashboardPage;
  return 'DashboardPage(id: ${_this.id}, name: ${_this.name}, widgets: ${_this.widgets})';
}


}

/// @nodoc
abstract mixin class $DashboardPageCopyWith<$Res>  {
  factory $DashboardPageCopyWith(DashboardPage value, $Res Function(DashboardPage) _then) = _$DashboardPageCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<DashboardWidgetConfig> widgets
});




}
/// @nodoc
class _$DashboardPageCopyWithImpl<$Res>
    implements $DashboardPageCopyWith<$Res> {
  _$DashboardPageCopyWithImpl(this._self, this._then);

  final DashboardPage _self;
  final $Res Function(DashboardPage) _then;

/// Create a copy of DashboardPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? widgets = null,}) {
  return _then(DashboardPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,widgets: null == widgets ? _self.widgets : widgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidgetConfig>,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardPage].
extension DashboardPagePatterns on DashboardPage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardPage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardPage value)  $default,){
final _that = this;
switch (_that) {
case _DashboardPage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardPage value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardPage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<DashboardWidgetConfig> widgets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardPage() when $default != null:
return $default(_that.id,_that.name,_that.widgets);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<DashboardWidgetConfig> widgets)  $default,) {final _that = this;
switch (_that) {
case _DashboardPage():
return $default(_that.id,_that.name,_that.widgets);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<DashboardWidgetConfig> widgets)?  $default,) {final _that = this;
switch (_that) {
case _DashboardPage() when $default != null:
return $default(_that.id,_that.name,_that.widgets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardPage implements DashboardPage {
  const _DashboardPage({required this.id, required this.name,  List<DashboardWidgetConfig> widgets = const <DashboardWidgetConfig>[]}): _widgets = widgets;
  factory _DashboardPage.fromJson(Map<String, dynamic> json) => _$DashboardPageFromJson(json);

@override final  String id;
@override final  String name;
 final  List<DashboardWidgetConfig> _widgets;
@override@JsonKey() List<DashboardWidgetConfig> get widgets {
  if (_widgets is EqualUnmodifiableListView) return _widgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_widgets);
}


/// Create a copy of DashboardPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardPageCopyWith<_DashboardPage> get copyWith => __$DashboardPageCopyWithImpl<_DashboardPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardPage&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.widgets, _widgets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_widgets));
}

@override
String toString() {
    return 'DashboardPage(id: $id, name: $name, widgets: $widgets)';
}


}

/// @nodoc
abstract mixin class _$DashboardPageCopyWith<$Res> implements $DashboardPageCopyWith<$Res> {
  factory _$DashboardPageCopyWith(_DashboardPage value, $Res Function(_DashboardPage) _then) = __$DashboardPageCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<DashboardWidgetConfig> widgets
});




}
/// @nodoc
class __$DashboardPageCopyWithImpl<$Res>
    implements _$DashboardPageCopyWith<$Res> {
  __$DashboardPageCopyWithImpl(this._self, this._then);

  final _DashboardPage _self;
  final $Res Function(_DashboardPage) _then;

/// Create a copy of DashboardPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? widgets = null,}) {
  return _then(_DashboardPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,widgets: null == widgets ? _self._widgets : widgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidgetConfig>,
  ));
}


}


/// @nodoc
mixin _$DashboardLayout {

 List<DashboardWidgetConfig> get widgets; List<DashboardPage> get pages; String get activePageId; bool get locked;
/// Create a copy of DashboardLayout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardLayoutCopyWith<DashboardLayout> get copyWith => _$DashboardLayoutCopyWithImpl<DashboardLayout>(this as DashboardLayout, _$identity);

  /// Serializes this DashboardLayout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardLayout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardLayout&&const DeepCollectionEquality().equals(other.widgets, _this.widgets)&&const DeepCollectionEquality().equals(other.pages, _this.pages)&&(identical(other.activePageId, _this.activePageId) || other.activePageId == _this.activePageId)&&(identical(other.locked, _this.locked) || other.locked == _this.locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardLayout;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.widgets),const DeepCollectionEquality().hash(_this.pages),_this.activePageId,_this.locked);
}

@override
String toString() {
  final _this = this as DashboardLayout;
  return 'DashboardLayout(widgets: ${_this.widgets}, pages: ${_this.pages}, activePageId: ${_this.activePageId}, locked: ${_this.locked})';
}


}

/// @nodoc
abstract mixin class $DashboardLayoutCopyWith<$Res>  {
  factory $DashboardLayoutCopyWith(DashboardLayout value, $Res Function(DashboardLayout) _then) = _$DashboardLayoutCopyWithImpl;
@useResult
$Res call({
 List<DashboardWidgetConfig> widgets, List<DashboardPage> pages, String activePageId, bool locked
});




}
/// @nodoc
class _$DashboardLayoutCopyWithImpl<$Res>
    implements $DashboardLayoutCopyWith<$Res> {
  _$DashboardLayoutCopyWithImpl(this._self, this._then);

  final DashboardLayout _self;
  final $Res Function(DashboardLayout) _then;

/// Create a copy of DashboardLayout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? widgets = null,Object? pages = null,Object? activePageId = null,Object? locked = null,}) {
  return _then(DashboardLayout(
widgets: null == widgets ? _self.widgets : widgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidgetConfig>,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<DashboardPage>,activePageId: null == activePageId ? _self.activePageId : activePageId // ignore: cast_nullable_to_non_nullable
as String,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardLayout].
extension DashboardLayoutPatterns on DashboardLayout {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardLayout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardLayout() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardLayout value)  $default,){
final _that = this;
switch (_that) {
case _DashboardLayout():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardLayout value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardLayout() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DashboardWidgetConfig> widgets,  List<DashboardPage> pages,  String activePageId,  bool locked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardLayout() when $default != null:
return $default(_that.widgets,_that.pages,_that.activePageId,_that.locked);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DashboardWidgetConfig> widgets,  List<DashboardPage> pages,  String activePageId,  bool locked)  $default,) {final _that = this;
switch (_that) {
case _DashboardLayout():
return $default(_that.widgets,_that.pages,_that.activePageId,_that.locked);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DashboardWidgetConfig> widgets,  List<DashboardPage> pages,  String activePageId,  bool locked)?  $default,) {final _that = this;
switch (_that) {
case _DashboardLayout() when $default != null:
return $default(_that.widgets,_that.pages,_that.activePageId,_that.locked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardLayout implements DashboardLayout {
  const _DashboardLayout({ List<DashboardWidgetConfig> widgets = const <DashboardWidgetConfig>[],  List<DashboardPage> pages = const <DashboardPage>[], this.activePageId = '', this.locked = false}): _widgets = widgets,_pages = pages;
  factory _DashboardLayout.fromJson(Map<String, dynamic> json) => _$DashboardLayoutFromJson(json);

 final  List<DashboardWidgetConfig> _widgets;
@override@JsonKey() List<DashboardWidgetConfig> get widgets {
  if (_widgets is EqualUnmodifiableListView) return _widgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_widgets);
}

 final  List<DashboardPage> _pages;
@override@JsonKey() List<DashboardPage> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}

@override@JsonKey() final  String activePageId;
@override@JsonKey() final  bool locked;

/// Create a copy of DashboardLayout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardLayoutCopyWith<_DashboardLayout> get copyWith => __$DashboardLayoutCopyWithImpl<_DashboardLayout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardLayoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardLayout&&const DeepCollectionEquality().equals(other.widgets, _widgets)&&const DeepCollectionEquality().equals(other.pages, _pages)&&(identical(other.activePageId, activePageId) || other.activePageId == activePageId)&&(identical(other.locked, locked) || other.locked == locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_widgets),const DeepCollectionEquality().hash(_pages),activePageId,locked);
}

@override
String toString() {
    return 'DashboardLayout(widgets: $widgets, pages: $pages, activePageId: $activePageId, locked: $locked)';
}


}

/// @nodoc
abstract mixin class _$DashboardLayoutCopyWith<$Res> implements $DashboardLayoutCopyWith<$Res> {
  factory _$DashboardLayoutCopyWith(_DashboardLayout value, $Res Function(_DashboardLayout) _then) = __$DashboardLayoutCopyWithImpl;
@override @useResult
$Res call({
 List<DashboardWidgetConfig> widgets, List<DashboardPage> pages, String activePageId, bool locked
});




}
/// @nodoc
class __$DashboardLayoutCopyWithImpl<$Res>
    implements _$DashboardLayoutCopyWith<$Res> {
  __$DashboardLayoutCopyWithImpl(this._self, this._then);

  final _DashboardLayout _self;
  final $Res Function(_DashboardLayout) _then;

/// Create a copy of DashboardLayout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? widgets = null,Object? pages = null,Object? activePageId = null,Object? locked = null,}) {
  return _then(_DashboardLayout(
widgets: null == widgets ? _self._widgets : widgets // ignore: cast_nullable_to_non_nullable
as List<DashboardWidgetConfig>,pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<DashboardPage>,activePageId: null == activePageId ? _self.activePageId : activePageId // ignore: cast_nullable_to_non_nullable
as String,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
