// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Project {

 String get id; String get name; String get description; String get icon; DateTime get createdAt; DateTime get updatedAt; BoardType get boardType; ConnectionProfile? get connectionProfile; DashboardLayout get dashboardLayout; String get notes; ProtocolSettings get protocolSettings; List<String> get sensorBindings; bool get sensorBindingsConfigured; List<String> get terminalQuickCommands;
/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectCopyWith<Project> get copyWith => _$ProjectCopyWithImpl<Project>(this as Project, _$identity);

  /// Serializes this Project to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Project;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Project&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.boardType, _this.boardType) || other.boardType == _this.boardType)&&(identical(other.connectionProfile, _this.connectionProfile) || other.connectionProfile == _this.connectionProfile)&&(identical(other.dashboardLayout, _this.dashboardLayout) || other.dashboardLayout == _this.dashboardLayout)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.protocolSettings, _this.protocolSettings) || other.protocolSettings == _this.protocolSettings)&&const DeepCollectionEquality().equals(other.sensorBindings, _this.sensorBindings)&&(identical(other.sensorBindingsConfigured, _this.sensorBindingsConfigured) || other.sensorBindingsConfigured == _this.sensorBindingsConfigured)&&const DeepCollectionEquality().equals(other.terminalQuickCommands, _this.terminalQuickCommands));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Project;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.icon,_this.createdAt,_this.updatedAt,_this.boardType,_this.connectionProfile,_this.dashboardLayout,_this.notes,_this.protocolSettings,const DeepCollectionEquality().hash(_this.sensorBindings),_this.sensorBindingsConfigured,const DeepCollectionEquality().hash(_this.terminalQuickCommands));
}

@override
String toString() {
  final _this = this as Project;
  return 'Project(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, icon: ${_this.icon}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, boardType: ${_this.boardType}, connectionProfile: ${_this.connectionProfile}, dashboardLayout: ${_this.dashboardLayout}, notes: ${_this.notes}, protocolSettings: ${_this.protocolSettings}, sensorBindings: ${_this.sensorBindings}, sensorBindingsConfigured: ${_this.sensorBindingsConfigured}, terminalQuickCommands: ${_this.terminalQuickCommands})';
}


}

/// @nodoc
abstract mixin class $ProjectCopyWith<$Res>  {
  factory $ProjectCopyWith(Project value, $Res Function(Project) _then) = _$ProjectCopyWithImpl;
@useResult
$Res call({
 String id, String name, String description, String icon, DateTime createdAt, DateTime updatedAt, BoardType boardType, ConnectionProfile? connectionProfile, DashboardLayout dashboardLayout, String notes, ProtocolSettings protocolSettings, List<String> sensorBindings, bool sensorBindingsConfigured, List<String> terminalQuickCommands
});


$DashboardLayoutCopyWith<$Res> get dashboardLayout;

}
/// @nodoc
class _$ProjectCopyWithImpl<$Res>
    implements $ProjectCopyWith<$Res> {
  _$ProjectCopyWithImpl(this._self, this._then);

  final Project _self;
  final $Res Function(Project) _then;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = null,Object? icon = null,Object? createdAt = null,Object? updatedAt = null,Object? boardType = null,Object? connectionProfile = freezed,Object? dashboardLayout = null,Object? notes = null,Object? protocolSettings = null,Object? sensorBindings = null,Object? sensorBindingsConfigured = null,Object? terminalQuickCommands = null,}) {
  return _then(Project(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,boardType: null == boardType ? _self.boardType : boardType // ignore: cast_nullable_to_non_nullable
as BoardType,connectionProfile: freezed == connectionProfile ? _self.connectionProfile : connectionProfile // ignore: cast_nullable_to_non_nullable
as ConnectionProfile?,dashboardLayout: null == dashboardLayout ? _self.dashboardLayout : dashboardLayout // ignore: cast_nullable_to_non_nullable
as DashboardLayout,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,protocolSettings: null == protocolSettings ? _self.protocolSettings : protocolSettings // ignore: cast_nullable_to_non_nullable
as ProtocolSettings,sensorBindings: null == sensorBindings ? _self.sensorBindings : sensorBindings // ignore: cast_nullable_to_non_nullable
as List<String>,sensorBindingsConfigured: null == sensorBindingsConfigured ? _self.sensorBindingsConfigured : sensorBindingsConfigured // ignore: cast_nullable_to_non_nullable
as bool,terminalQuickCommands: null == terminalQuickCommands ? _self.terminalQuickCommands : terminalQuickCommands // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardLayoutCopyWith<$Res> get dashboardLayout {
  
  return $DashboardLayoutCopyWith<$Res>(_self.dashboardLayout, (value) {
    return _then(_self.copyWith(dashboardLayout: value));
  });
}
}


/// Adds pattern-matching-related methods to [Project].
extension ProjectPatterns on Project {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Project value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Project() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Project value)  $default,){
final _that = this;
switch (_that) {
case _Project():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Project value)?  $default,){
final _that = this;
switch (_that) {
case _Project() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String description,  String icon,  DateTime createdAt,  DateTime updatedAt,  BoardType boardType,  ConnectionProfile? connectionProfile,  DashboardLayout dashboardLayout,  String notes,  ProtocolSettings protocolSettings,  List<String> sensorBindings,  bool sensorBindingsConfigured,  List<String> terminalQuickCommands)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Project() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.createdAt,_that.updatedAt,_that.boardType,_that.connectionProfile,_that.dashboardLayout,_that.notes,_that.protocolSettings,_that.sensorBindings,_that.sensorBindingsConfigured,_that.terminalQuickCommands);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String description,  String icon,  DateTime createdAt,  DateTime updatedAt,  BoardType boardType,  ConnectionProfile? connectionProfile,  DashboardLayout dashboardLayout,  String notes,  ProtocolSettings protocolSettings,  List<String> sensorBindings,  bool sensorBindingsConfigured,  List<String> terminalQuickCommands)  $default,) {final _that = this;
switch (_that) {
case _Project():
return $default(_that.id,_that.name,_that.description,_that.icon,_that.createdAt,_that.updatedAt,_that.boardType,_that.connectionProfile,_that.dashboardLayout,_that.notes,_that.protocolSettings,_that.sensorBindings,_that.sensorBindingsConfigured,_that.terminalQuickCommands);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String description,  String icon,  DateTime createdAt,  DateTime updatedAt,  BoardType boardType,  ConnectionProfile? connectionProfile,  DashboardLayout dashboardLayout,  String notes,  ProtocolSettings protocolSettings,  List<String> sensorBindings,  bool sensorBindingsConfigured,  List<String> terminalQuickCommands)?  $default,) {final _that = this;
switch (_that) {
case _Project() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.icon,_that.createdAt,_that.updatedAt,_that.boardType,_that.connectionProfile,_that.dashboardLayout,_that.notes,_that.protocolSettings,_that.sensorBindings,_that.sensorBindingsConfigured,_that.terminalQuickCommands);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Project implements Project {
  const _Project({required this.id, required this.name, this.description = '', this.icon = 'memory', required this.createdAt, required this.updatedAt, required this.boardType, this.connectionProfile, this.dashboardLayout = const DashboardLayout(), this.notes = '', this.protocolSettings = const ProtocolSettings(),  List<String> sensorBindings = const <String>[], this.sensorBindingsConfigured = false,  List<String> terminalQuickCommands = const <String>[]}): _sensorBindings = sensorBindings,_terminalQuickCommands = terminalQuickCommands;
  factory _Project.fromJson(Map<String, dynamic> json) => _$ProjectFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String description;
@override@JsonKey() final  String icon;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  BoardType boardType;
@override final  ConnectionProfile? connectionProfile;
@override@JsonKey() final  DashboardLayout dashboardLayout;
@override@JsonKey() final  String notes;
@override@JsonKey() final  ProtocolSettings protocolSettings;
 final  List<String> _sensorBindings;
@override@JsonKey() List<String> get sensorBindings {
  if (_sensorBindings is EqualUnmodifiableListView) return _sensorBindings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sensorBindings);
}

@override@JsonKey() final  bool sensorBindingsConfigured;
 final  List<String> _terminalQuickCommands;
@override@JsonKey() List<String> get terminalQuickCommands {
  if (_terminalQuickCommands is EqualUnmodifiableListView) return _terminalQuickCommands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_terminalQuickCommands);
}


/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectCopyWith<_Project> get copyWith => __$ProjectCopyWithImpl<_Project>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Project&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.boardType, boardType) || other.boardType == boardType)&&(identical(other.connectionProfile, connectionProfile) || other.connectionProfile == connectionProfile)&&(identical(other.dashboardLayout, dashboardLayout) || other.dashboardLayout == dashboardLayout)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.protocolSettings, protocolSettings) || other.protocolSettings == protocolSettings)&&const DeepCollectionEquality().equals(other.sensorBindings, _sensorBindings)&&(identical(other.sensorBindingsConfigured, sensorBindingsConfigured) || other.sensorBindingsConfigured == sensorBindingsConfigured)&&const DeepCollectionEquality().equals(other.terminalQuickCommands, _terminalQuickCommands));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,icon,createdAt,updatedAt,boardType,connectionProfile,dashboardLayout,notes,protocolSettings,const DeepCollectionEquality().hash(_sensorBindings),sensorBindingsConfigured,const DeepCollectionEquality().hash(_terminalQuickCommands));
}

@override
String toString() {
    return 'Project(id: $id, name: $name, description: $description, icon: $icon, createdAt: $createdAt, updatedAt: $updatedAt, boardType: $boardType, connectionProfile: $connectionProfile, dashboardLayout: $dashboardLayout, notes: $notes, protocolSettings: $protocolSettings, sensorBindings: $sensorBindings, sensorBindingsConfigured: $sensorBindingsConfigured, terminalQuickCommands: $terminalQuickCommands)';
}


}

/// @nodoc
abstract mixin class _$ProjectCopyWith<$Res> implements $ProjectCopyWith<$Res> {
  factory _$ProjectCopyWith(_Project value, $Res Function(_Project) _then) = __$ProjectCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String description, String icon, DateTime createdAt, DateTime updatedAt, BoardType boardType, ConnectionProfile? connectionProfile, DashboardLayout dashboardLayout, String notes, ProtocolSettings protocolSettings, List<String> sensorBindings, bool sensorBindingsConfigured, List<String> terminalQuickCommands
});


@override $DashboardLayoutCopyWith<$Res> get dashboardLayout;

}
/// @nodoc
class __$ProjectCopyWithImpl<$Res>
    implements _$ProjectCopyWith<$Res> {
  __$ProjectCopyWithImpl(this._self, this._then);

  final _Project _self;
  final $Res Function(_Project) _then;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = null,Object? icon = null,Object? createdAt = null,Object? updatedAt = null,Object? boardType = null,Object? connectionProfile = freezed,Object? dashboardLayout = null,Object? notes = null,Object? protocolSettings = null,Object? sensorBindings = null,Object? sensorBindingsConfigured = null,Object? terminalQuickCommands = null,}) {
  return _then(_Project(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,boardType: null == boardType ? _self.boardType : boardType // ignore: cast_nullable_to_non_nullable
as BoardType,connectionProfile: freezed == connectionProfile ? _self.connectionProfile : connectionProfile // ignore: cast_nullable_to_non_nullable
as ConnectionProfile?,dashboardLayout: null == dashboardLayout ? _self.dashboardLayout : dashboardLayout // ignore: cast_nullable_to_non_nullable
as DashboardLayout,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,protocolSettings: null == protocolSettings ? _self.protocolSettings : protocolSettings // ignore: cast_nullable_to_non_nullable
as ProtocolSettings,sensorBindings: null == sensorBindings ? _self._sensorBindings : sensorBindings // ignore: cast_nullable_to_non_nullable
as List<String>,sensorBindingsConfigured: null == sensorBindingsConfigured ? _self.sensorBindingsConfigured : sensorBindingsConfigured // ignore: cast_nullable_to_non_nullable
as bool,terminalQuickCommands: null == terminalQuickCommands ? _self._terminalQuickCommands : terminalQuickCommands // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardLayoutCopyWith<$Res> get dashboardLayout {
  
  return $DashboardLayoutCopyWith<$Res>(_self.dashboardLayout, (value) {
    return _then(_self.copyWith(dashboardLayout: value));
  });
}
}

// dart format on
