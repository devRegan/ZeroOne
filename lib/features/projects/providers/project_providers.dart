import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../data/database/app_database.dart';
import '../data/repositories/drift_code_snippet_repository.dart';
import '../data/repositories/drift_project_repository.dart';
import '../data/secure/flutter_credential_store.dart';
import '../data/services/project_file_service.dart';
import '../domain/repositories/code_snippet_repository.dart';
import '../domain/repositories/credential_store.dart';
import '../domain/repositories/project_repository.dart';
import '../domain/services/project_export_codec.dart';
import '../domain/models/project.dart';
import '../domain/models/code_snippet.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(_closeDatabase(database)));
  return database;
});

final credentialStoreProvider = Provider<CredentialStore>(
  (ref) => FlutterCredentialStore(),
);

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return DriftProjectRepository(
    database: ref.watch(appDatabaseProvider),
    credentialStore: ref.watch(credentialStoreProvider),
  );
});

final codeSnippetRepositoryProvider = Provider<CodeSnippetRepository>((ref) {
  return DriftCodeSnippetRepository(database: ref.watch(appDatabaseProvider));
});

final projectExportCodecProvider = Provider<ProjectExportCodec>(
  (ref) => const ProjectExportCodec(),
);

final projectFileServiceProvider = Provider<ProjectFileService>((ref) {
  return ProjectFileService(
    projectRepository: ref.watch(projectRepositoryProvider),
    codeSnippetRepository: ref.watch(codeSnippetRepositoryProvider),
    codec: ref.watch(projectExportCodecProvider),
  );
});

final projectsProvider = StreamProvider.autoDispose<List<Project>>((ref) {
  return ref.watch(projectRepositoryProvider).watchAll();
});

final codeLibraryProjectsProvider =
    FutureProvider.autoDispose<List<Project>>((ref) {
      return ref.watch(projectRepositoryProvider).watchAll().first;
    });

final projectProvider = FutureProvider.autoDispose.family<Project?, String>((
  ref,
  id,
) {
  return ref.watch(projectRepositoryProvider).findById(id);
});

final projectCodeSnippetsProvider = StreamProvider.autoDispose
    .family<List<CodeSnippet>, String>((ref, id) {
      return ref.watch(codeSnippetRepositoryProvider).watchByProject(id);
    });

final codeSnippetsProvider = FutureProvider.autoDispose<List<CodeSnippet>>((
  ref,
) {
  return ref.watch(codeSnippetRepositoryProvider).getAll();
});

Future<void> _closeDatabase(AppDatabase database) async {
  try {
    await database.close();
  } catch (error, stackTrace) {
    appLogger.e(
      'Could not close the local project database.',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
