import 'package:freezed_annotation/freezed_annotation.dart';

import 'code_snippet.dart';
import 'project.dart';

part 'project_export_bundle.freezed.dart';
part 'project_export_bundle.g.dart';

@freezed
abstract class ProjectExportBundle with _$ProjectExportBundle {
  const factory ProjectExportBundle({
    required int schemaVersion,
    required Project project,
    @Default(<CodeSnippet>[]) List<CodeSnippet> codeSnippets,
  }) = _ProjectExportBundle;

  factory ProjectExportBundle.fromJson(Map<String, dynamic> json) =>
      _$ProjectExportBundleFromJson(json);
}
