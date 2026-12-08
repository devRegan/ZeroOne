// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project_export_bundle.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProjectExportBundle {

 int get schemaVersion; Project get project; List<CodeSnippet> get codeSnippets;
/// Create a copy of ProjectExportBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectExportBundleCopyWith<ProjectExportBundle> get copyWith => _$ProjectExportBundleCopyWithImpl<ProjectExportBundle>(this as ProjectExportBundle, _$identity);

  /// Serializes this ProjectExportBundle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProjectExportBundle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectExportBundle&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.project, _this.project) || other.project == _this.project)&&const DeepCollectionEquality().equals(other.codeSnippets, _this.codeSnippets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProjectExportBundle;
  return Object.hash(runtimeType,_this.schemaVersion,_this.project,const DeepCollectionEquality().hash(_this.codeSnippets));
}

@override
String toString() {
  final _this = this as ProjectExportBundle;
  return 'ProjectExportBundle(schemaVersion: ${_this.schemaVersion}, project: ${_this.project}, codeSnippets: ${_this.codeSnippets})';
}


}

/// @nodoc
abstract mixin class $ProjectExportBundleCopyWith<$Res>  {
  factory $ProjectExportBundleCopyWith(ProjectExportBundle value, $Res Function(ProjectExportBundle) _then) = _$ProjectExportBundleCopyWithImpl;
@useResult
$Res call({
 int schemaVersion, Project project, List<CodeSnippet> codeSnippets
});


$ProjectCopyWith<$Res> get project;

}
/// @nodoc
class _$ProjectExportBundleCopyWithImpl<$Res>
    implements $ProjectExportBundleCopyWith<$Res> {
  _$ProjectExportBundleCopyWithImpl(this._self, this._then);

  final ProjectExportBundle _self;
  final $Res Function(ProjectExportBundle) _then;

/// Create a copy of ProjectExportBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? project = null,Object? codeSnippets = null,}) {
  return _then(ProjectExportBundle(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,project: null == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as Project,codeSnippets: null == codeSnippets ? _self.codeSnippets : codeSnippets // ignore: cast_nullable_to_non_nullable
as List<CodeSnippet>,
  ));
}
/// Create a copy of ProjectExportBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectCopyWith<$Res> get project {
  
  return $ProjectCopyWith<$Res>(_self.project, (value) {
    return _then(_self.copyWith(project: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProjectExportBundle].
extension ProjectExportBundlePatterns on ProjectExportBundle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectExportBundle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectExportBundle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectExportBundle value)  $default,){
final _that = this;
switch (_that) {
case _ProjectExportBundle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectExportBundle value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectExportBundle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int schemaVersion,  Project project,  List<CodeSnippet> codeSnippets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectExportBundle() when $default != null:
return $default(_that.schemaVersion,_that.project,_that.codeSnippets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int schemaVersion,  Project project,  List<CodeSnippet> codeSnippets)  $default,) {final _that = this;
switch (_that) {
case _ProjectExportBundle():
return $default(_that.schemaVersion,_that.project,_that.codeSnippets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int schemaVersion,  Project project,  List<CodeSnippet> codeSnippets)?  $default,) {final _that = this;
switch (_that) {
case _ProjectExportBundle() when $default != null:
return $default(_that.schemaVersion,_that.project,_that.codeSnippets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProjectExportBundle implements ProjectExportBundle {
  const _ProjectExportBundle({required this.schemaVersion, required this.project,  List<CodeSnippet> codeSnippets = const <CodeSnippet>[]}): _codeSnippets = codeSnippets;
  factory _ProjectExportBundle.fromJson(Map<String, dynamic> json) => _$ProjectExportBundleFromJson(json);

@override final  int schemaVersion;
@override final  Project project;
 final  List<CodeSnippet> _codeSnippets;
@override@JsonKey() List<CodeSnippet> get codeSnippets {
  if (_codeSnippets is EqualUnmodifiableListView) return _codeSnippets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_codeSnippets);
}


/// Create a copy of ProjectExportBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectExportBundleCopyWith<_ProjectExportBundle> get copyWith => __$ProjectExportBundleCopyWithImpl<_ProjectExportBundle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectExportBundleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectExportBundle&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.project, project) || other.project == project)&&const DeepCollectionEquality().equals(other.codeSnippets, _codeSnippets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,schemaVersion,project,const DeepCollectionEquality().hash(_codeSnippets));
}

@override
String toString() {
    return 'ProjectExportBundle(schemaVersion: $schemaVersion, project: $project, codeSnippets: $codeSnippets)';
}


}

/// @nodoc
abstract mixin class _$ProjectExportBundleCopyWith<$Res> implements $ProjectExportBundleCopyWith<$Res> {
  factory _$ProjectExportBundleCopyWith(_ProjectExportBundle value, $Res Function(_ProjectExportBundle) _then) = __$ProjectExportBundleCopyWithImpl;
@override @useResult
$Res call({
 int schemaVersion, Project project, List<CodeSnippet> codeSnippets
});


@override $ProjectCopyWith<$Res> get project;

}
/// @nodoc
class __$ProjectExportBundleCopyWithImpl<$Res>
    implements _$ProjectExportBundleCopyWith<$Res> {
  __$ProjectExportBundleCopyWithImpl(this._self, this._then);

  final _ProjectExportBundle _self;
  final $Res Function(_ProjectExportBundle) _then;

/// Create a copy of ProjectExportBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? schemaVersion = null,Object? project = null,Object? codeSnippets = null,}) {
  return _then(_ProjectExportBundle(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,project: null == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as Project,codeSnippets: null == codeSnippets ? _self._codeSnippets : codeSnippets // ignore: cast_nullable_to_non_nullable
as List<CodeSnippet>,
  ));
}

/// Create a copy of ProjectExportBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectCopyWith<$Res> get project {
  
  return $ProjectCopyWith<$Res>(_self.project, (value) {
    return _then(_self.copyWith(project: value));
  });
}
}

// dart format on
