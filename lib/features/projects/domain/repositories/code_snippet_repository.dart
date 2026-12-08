import '../models/code_snippet.dart';

abstract interface class CodeSnippetRepository {
  Future<List<CodeSnippet>> getAll();

  Stream<List<CodeSnippet>> watchByProject(String projectId);

  Future<CodeSnippet?> findById(String id);

  Future<void> create(CodeSnippet codeSnippet);

  Future<void> update(CodeSnippet codeSnippet);

  Future<void> delete(String id);

  Future<CodeSnippet> duplicate(String id);
}
