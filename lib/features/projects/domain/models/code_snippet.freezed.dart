// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'code_snippet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CodeSnippet {

 String get id; String get title; String get language; String get content; String get fileName; BoardType? get board; List<String> get tags; String get notes; String get wiringNotes; List<String> get libraries; String? get projectId;
/// Create a copy of CodeSnippet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeSnippetCopyWith<CodeSnippet> get copyWith => _$CodeSnippetCopyWithImpl<CodeSnippet>(this as CodeSnippet, _$identity);

  /// Serializes this CodeSnippet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CodeSnippet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeSnippet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.board, _this.board) || other.board == _this.board)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.wiringNotes, _this.wiringNotes) || other.wiringNotes == _this.wiringNotes)&&const DeepCollectionEquality().equals(other.libraries, _this.libraries)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CodeSnippet;
  return Object.hash(runtimeType,_this.id,_this.title,_this.language,_this.content,_this.fileName,_this.board,const DeepCollectionEquality().hash(_this.tags),_this.notes,_this.wiringNotes,const DeepCollectionEquality().hash(_this.libraries),_this.projectId);
}

@override
String toString() {
  final _this = this as CodeSnippet;
  return 'CodeSnippet(id: ${_this.id}, title: ${_this.title}, language: ${_this.language}, content: ${_this.content}, fileName: ${_this.fileName}, board: ${_this.board}, tags: ${_this.tags}, notes: ${_this.notes}, wiringNotes: ${_this.wiringNotes}, libraries: ${_this.libraries}, projectId: ${_this.projectId})';
}


}

/// @nodoc
abstract mixin class $CodeSnippetCopyWith<$Res>  {
  factory $CodeSnippetCopyWith(CodeSnippet value, $Res Function(CodeSnippet) _then) = _$CodeSnippetCopyWithImpl;
@useResult
$Res call({
 String id, String title, String language, String content, String fileName, BoardType? board, List<String> tags, String notes, String wiringNotes, List<String> libraries, String? projectId
});




}
/// @nodoc
class _$CodeSnippetCopyWithImpl<$Res>
    implements $CodeSnippetCopyWith<$Res> {
  _$CodeSnippetCopyWithImpl(this._self, this._then);

  final CodeSnippet _self;
  final $Res Function(CodeSnippet) _then;

/// Create a copy of CodeSnippet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? language = null,Object? content = null,Object? fileName = null,Object? board = freezed,Object? tags = null,Object? notes = null,Object? wiringNotes = null,Object? libraries = null,Object? projectId = freezed,}) {
  return _then(CodeSnippet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,board: freezed == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as BoardType?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,wiringNotes: null == wiringNotes ? _self.wiringNotes : wiringNotes // ignore: cast_nullable_to_non_nullable
as String,libraries: null == libraries ? _self.libraries : libraries // ignore: cast_nullable_to_non_nullable
as List<String>,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeSnippet].
extension CodeSnippetPatterns on CodeSnippet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodeSnippet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodeSnippet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodeSnippet value)  $default,){
final _that = this;
switch (_that) {
case _CodeSnippet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodeSnippet value)?  $default,){
final _that = this;
switch (_that) {
case _CodeSnippet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String language,  String content,  String fileName,  BoardType? board,  List<String> tags,  String notes,  String wiringNotes,  List<String> libraries,  String? projectId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodeSnippet() when $default != null:
return $default(_that.id,_that.title,_that.language,_that.content,_that.fileName,_that.board,_that.tags,_that.notes,_that.wiringNotes,_that.libraries,_that.projectId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String language,  String content,  String fileName,  BoardType? board,  List<String> tags,  String notes,  String wiringNotes,  List<String> libraries,  String? projectId)  $default,) {final _that = this;
switch (_that) {
case _CodeSnippet():
return $default(_that.id,_that.title,_that.language,_that.content,_that.fileName,_that.board,_that.tags,_that.notes,_that.wiringNotes,_that.libraries,_that.projectId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String language,  String content,  String fileName,  BoardType? board,  List<String> tags,  String notes,  String wiringNotes,  List<String> libraries,  String? projectId)?  $default,) {final _that = this;
switch (_that) {
case _CodeSnippet() when $default != null:
return $default(_that.id,_that.title,_that.language,_that.content,_that.fileName,_that.board,_that.tags,_that.notes,_that.wiringNotes,_that.libraries,_that.projectId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CodeSnippet implements CodeSnippet {
  const _CodeSnippet({required this.id, required this.title, required this.language, required this.content, this.fileName = '', this.board,  List<String> tags = const <String>[], this.notes = '', this.wiringNotes = '',  List<String> libraries = const <String>[], this.projectId}): _tags = tags,_libraries = libraries;
  factory _CodeSnippet.fromJson(Map<String, dynamic> json) => _$CodeSnippetFromJson(json);

@override final  String id;
@override final  String title;
@override final  String language;
@override final  String content;
@override@JsonKey() final  String fileName;
@override final  BoardType? board;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  String notes;
@override@JsonKey() final  String wiringNotes;
 final  List<String> _libraries;
@override@JsonKey() List<String> get libraries {
  if (_libraries is EqualUnmodifiableListView) return _libraries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_libraries);
}

@override final  String? projectId;

/// Create a copy of CodeSnippet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeSnippetCopyWith<_CodeSnippet> get copyWith => __$CodeSnippetCopyWithImpl<_CodeSnippet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CodeSnippetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeSnippet&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.language, language) || other.language == language)&&(identical(other.content, content) || other.content == content)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.board, board) || other.board == board)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.wiringNotes, wiringNotes) || other.wiringNotes == wiringNotes)&&const DeepCollectionEquality().equals(other.libraries, _libraries)&&(identical(other.projectId, projectId) || other.projectId == projectId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,language,content,fileName,board,const DeepCollectionEquality().hash(_tags),notes,wiringNotes,const DeepCollectionEquality().hash(_libraries),projectId);
}

@override
String toString() {
    return 'CodeSnippet(id: $id, title: $title, language: $language, content: $content, fileName: $fileName, board: $board, tags: $tags, notes: $notes, wiringNotes: $wiringNotes, libraries: $libraries, projectId: $projectId)';
}


}

/// @nodoc
abstract mixin class _$CodeSnippetCopyWith<$Res> implements $CodeSnippetCopyWith<$Res> {
  factory _$CodeSnippetCopyWith(_CodeSnippet value, $Res Function(_CodeSnippet) _then) = __$CodeSnippetCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String language, String content, String fileName, BoardType? board, List<String> tags, String notes, String wiringNotes, List<String> libraries, String? projectId
});




}
/// @nodoc
class __$CodeSnippetCopyWithImpl<$Res>
    implements _$CodeSnippetCopyWith<$Res> {
  __$CodeSnippetCopyWithImpl(this._self, this._then);

  final _CodeSnippet _self;
  final $Res Function(_CodeSnippet) _then;

/// Create a copy of CodeSnippet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? language = null,Object? content = null,Object? fileName = null,Object? board = freezed,Object? tags = null,Object? notes = null,Object? wiringNotes = null,Object? libraries = null,Object? projectId = freezed,}) {
  return _then(_CodeSnippet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,board: freezed == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as BoardType?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,wiringNotes: null == wiringNotes ? _self.wiringNotes : wiringNotes // ignore: cast_nullable_to_non_nullable
as String,libraries: null == libraries ? _self._libraries : libraries // ignore: cast_nullable_to_non_nullable
as List<String>,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
