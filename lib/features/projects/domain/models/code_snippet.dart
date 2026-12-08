import 'package:freezed_annotation/freezed_annotation.dart';

import 'board_type.dart';

part 'code_snippet.freezed.dart';
part 'code_snippet.g.dart';

@freezed
abstract class CodeSnippet with _$CodeSnippet {
  const factory CodeSnippet({
    required String id,
    required String title,
    required String language,
    required String content,
    @Default('') String fileName,
    BoardType? board,
    @Default(<String>[]) List<String> tags,
    @Default('') String notes,
    @Default('') String wiringNotes,
    @Default(<String>[]) List<String> libraries,
    String? projectId,
  }) = _CodeSnippet;

  factory CodeSnippet.fromJson(Map<String, dynamic> json) =>
      _$CodeSnippetFromJson(json);
}
