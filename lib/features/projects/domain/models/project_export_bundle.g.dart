// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_export_bundle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProjectExportBundle _$ProjectExportBundleFromJson(Map<String, dynamic> json) =>
    _ProjectExportBundle(
      schemaVersion: (json['schemaVersion'] as num).toInt(),
      project: Project.fromJson(json['project'] as Map<String, dynamic>),
      codeSnippets:
          (json['codeSnippets'] as List<dynamic>?)
              ?.map((e) => CodeSnippet.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CodeSnippet>[],
    );

Map<String, dynamic> _$ProjectExportBundleToJson(
  _ProjectExportBundle instance,
) => <String, dynamic>{
  'schemaVersion': instance.schemaVersion,
  'project': instance.project,
  'codeSnippets': instance.codeSnippets,
};
