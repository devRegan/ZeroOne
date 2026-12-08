import 'code_snippet.dart';
import 'project.dart';

final class DeletedProjectSnapshot {
  const DeletedProjectSnapshot({
    required this.project,
    required this.codeSnippets,
  });

  final Project project;
  final List<CodeSnippet> codeSnippets;
}
