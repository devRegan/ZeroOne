import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/logging/app_logger.dart';
import '../../domain/models/code_snippet.dart';
import '../../domain/models/deleted_project_snapshot.dart';
import '../../domain/models/project.dart';
import '../../domain/repositories/credential_store.dart';
import '../../domain/repositories/project_repository.dart';
import '../database/app_database.dart';

class DriftProjectRepository implements ProjectRepository {
  DriftProjectRepository({
    required this.database,
    required this.credentialStore,
    this.uuid = const Uuid(),
  });

  final AppDatabase database;
  final CredentialStore credentialStore;
  final Uuid uuid;

  AppDatabase get _database => database;
  CredentialStore get _credentialStore => credentialStore;
  Uuid get _uuid => uuid;

  @override
  Stream<List<Project>> watchAll() {
    final query = _database.select(_database.projectEntries)
      ..orderBy([
        (project) => OrderingTerm.desc(project.updatedAtMicros),
        (project) => OrderingTerm.asc(project.name),
      ]);
    return query.watch().asyncMap(
      (rows) => Future.wait(rows.map(_hydrateProject)),
    );
  }

  @override
  Future<Project?> findById(String id) async {
    final query = _database.select(_database.projectEntries)
      ..where((project) => project.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _hydrateProject(row);
  }

  @override
  Future<void> create(Project project) async {
    _validateId(project.id);
    final existing = await (_database.select(
      _database.projectEntries,
    )..where((row) => row.id.equals(project.id))).getSingleOrNull();
    if (existing != null) {
      throw StateError('A project with ID "${project.id}" already exists.');
    }

    await _changeCredentials(project, () async {
      await _database
          .into(_database.projectEntries)
          .insert(_projectCompanion(project));
    });
  }

  @override
  Future<void> update(Project project) async {
    _validateId(project.id);
    final existing = await (_database.select(
      _database.projectEntries,
    )..where((row) => row.id.equals(project.id))).getSingleOrNull();
    if (existing == null) {
      throw StateError('Project "${project.id}" does not exist.');
    }

    await _changeCredentials(project, () async {
      final changed =
          await (_database.update(_database.projectEntries)
                ..where((row) => row.id.equals(project.id)))
              .write(_projectCompanion(project));
      if (changed != 1) {
        throw StateError('Project "${project.id}" could not be updated.');
      }
    });
  }

  @override
  Future<DeletedProjectSnapshot?> delete(String id) async {
    final project = await findById(id);
    if (project == null) {
      return null;
    }
    final codeSnippets = await _findCodeSnippets(id);
    final snapshot = DeletedProjectSnapshot(
      project: project,
      codeSnippets: codeSnippets,
    );

    await _changeCredentialsForId(id, const {}, () async {
      await _database.transaction(() async {
        await (_database.delete(
          _database.codeSnippetEntries,
        )..where((snippet) => snippet.projectId.equals(id))).go();
        await (_database.delete(
          _database.projectEntries,
        )..where((row) => row.id.equals(id))).go();
      });
    });
    return snapshot;
  }

  @override
  Future<void> restore(DeletedProjectSnapshot snapshot) async {
    await importBundle(snapshot.project, snapshot.codeSnippets);
  }

  @override
  Future<Project> duplicate(String id) async {
    final source = await findById(id);
    if (source == null) {
      throw StateError('Project "$id" does not exist.');
    }
    final newId = _uuid.v4();
    final now = DateTime.now();
    final duplicate = source.copyWith(
      id: newId,
      name: '${source.name} (copy)',
      createdAt: now,
      updatedAt: now,
    );
    final snippets = (await _findCodeSnippets(id))
        .map((snippet) => snippet.copyWith(id: _uuid.v4(), projectId: newId))
        .toList(growable: false);
    await importBundle(duplicate, snippets);
    return duplicate;
  }

  @override
  Future<void> importBundle(
    Project project,
    List<CodeSnippet> codeSnippets,
  ) async {
    _validateId(project.id);
    for (final snippet in codeSnippets) {
      if (snippet.projectId != null && snippet.projectId != project.id) {
        throw ArgumentError.value(
          snippet.projectId,
          'codeSnippets',
          'Every imported snippet must belong to this project.',
        );
      }
    }
    final existing = await (_database.select(
      _database.projectEntries,
    )..where((row) => row.id.equals(project.id))).getSingleOrNull();
    if (existing != null) {
      throw StateError('A project with ID "${project.id}" already exists.');
    }

    await _changeCredentials(project, () async {
      await _database.transaction(() async {
        await _database
            .into(_database.projectEntries)
            .insert(_projectCompanion(project));
        for (final snippet in codeSnippets) {
          await _database
              .into(_database.codeSnippetEntries)
              .insert(
                _snippetCompanion(
                  snippet.projectId == null
                      ? snippet.copyWith(projectId: project.id)
                      : snippet,
                ),
              );
        }
      });
    });
  }

  Future<Project> _hydrateProject(ProjectEntry row) async {
    final Object? decoded = jsonDecode(row.payload);
    if (decoded is! Map) {
      throw const FormatException('Stored project data is invalid.');
    }
    final project = Project.fromJson(Map<String, dynamic>.from(decoded));
    final credentials = await _credentialStore.read(project.id);
    final connectionProfile = project.connectionProfile;
    if (connectionProfile == null) {
      return project;
    }
    return project.copyWith(
      connectionProfile: connectionProfile.copyWith(credentials: credentials),
    );
  }

  Future<List<CodeSnippet>> _findCodeSnippets(String projectId) async {
    final rows = await (_database.select(
      _database.codeSnippetEntries,
    )..where((snippet) => snippet.projectId.equals(projectId))).get();
    return rows.map(_decodeCodeSnippet).toList(growable: false);
  }

  CodeSnippet _decodeCodeSnippet(CodeSnippetEntry row) {
    final Object? decoded = jsonDecode(row.payload);
    if (decoded is! Map) {
      throw const FormatException('Stored code snippet data is invalid.');
    }
    return CodeSnippet.fromJson(Map<String, dynamic>.from(decoded));
  }

  ProjectEntriesCompanion _projectCompanion(Project project) {
    final profile = project.connectionProfile;
    final storedProject = profile == null
        ? project
        : project.copyWith(
            connectionProfile: profile.copyWith(credentials: const {}),
          );
    return ProjectEntriesCompanion(
      id: Value(project.id),
      name: Value(project.name),
      createdAtMicros: Value(project.createdAt.toUtc().microsecondsSinceEpoch),
      updatedAtMicros: Value(project.updatedAt.toUtc().microsecondsSinceEpoch),
      payload: Value(jsonEncode(storedProject.toJson())),
    );
  }

  CodeSnippetEntriesCompanion _snippetCompanion(CodeSnippet snippet) {
    return CodeSnippetEntriesCompanion(
      id: Value(snippet.id),
      projectId: Value(snippet.projectId),
      title: Value(snippet.title),
      payload: Value(jsonEncode(snippet.toJson())),
    );
  }

  Future<void> _changeCredentials(
    Project project,
    Future<void> Function() persist,
  ) {
    return _changeCredentialsForId(
      project.id,
      project.connectionProfile?.credentials ?? const {},
      persist,
    );
  }

  Future<void> _changeCredentialsForId(
    String projectId,
    Map<String, String> updatedCredentials,
    Future<void> Function() persist,
  ) async {
    final previousCredentials = await _credentialStore.read(projectId);
    await _credentialStore.write(projectId, updatedCredentials);
    try {
      await persist();
    } catch (error, stackTrace) {
      try {
        await _credentialStore.write(projectId, previousCredentials);
      } catch (restoreError, restoreStackTrace) {
        appLogger.e(
          'Could not restore project credentials after a database failure.',
          error: restoreError,
          stackTrace: restoreStackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  void _validateId(String id) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Project ID cannot be empty.');
    }
  }
}
