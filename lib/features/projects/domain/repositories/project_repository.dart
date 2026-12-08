import '../models/code_snippet.dart';
import '../models/deleted_project_snapshot.dart';
import '../models/project.dart';

abstract interface class ProjectRepository {
  Stream<List<Project>> watchAll();

  Future<Project?> findById(String id);

  Future<void> create(Project project);

  Future<void> update(Project project);

  Future<DeletedProjectSnapshot?> delete(String id);

  Future<void> restore(DeletedProjectSnapshot snapshot);

  Future<Project> duplicate(String id);

  Future<void> importBundle(Project project, List<CodeSnippet> codeSnippets);
}
