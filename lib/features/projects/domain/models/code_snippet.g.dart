// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_snippet.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CodeSnippet _$CodeSnippetFromJson(Map<String, dynamic> json) => _CodeSnippet(
  id: json['id'] as String,
  title: json['title'] as String,
  language: json['language'] as String,
  content: json['content'] as String,
  fileName: json['fileName'] as String? ?? '',
  board: $enumDecodeNullable(_$BoardTypeEnumMap, json['board']),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  notes: json['notes'] as String? ?? '',
  wiringNotes: json['wiringNotes'] as String? ?? '',
  libraries:
      (json['libraries'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  projectId: json['projectId'] as String?,
);

Map<String, dynamic> _$CodeSnippetToJson(_CodeSnippet instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'language': instance.language,
      'content': instance.content,
      'fileName': instance.fileName,
      'board': _$BoardTypeEnumMap[instance.board],
      'tags': instance.tags,
      'notes': instance.notes,
      'wiringNotes': instance.wiringNotes,
      'libraries': instance.libraries,
      'projectId': instance.projectId,
    };

const _$BoardTypeEnumMap = {
  BoardType.arduino: 'arduino',
  BoardType.esp32: 'esp32',
  BoardType.esp8266: 'esp8266',
  BoardType.other: 'other',
};
