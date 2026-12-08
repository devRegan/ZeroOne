import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/core/errors/result.dart';
import 'package:maker_hub/features/projects/data/database/app_database.dart';
import 'package:maker_hub/features/projects/data/repositories/drift_code_snippet_repository.dart';
import 'package:maker_hub/features/projects/data/repositories/drift_project_repository.dart';
import 'package:maker_hub/features/projects/data/services/project_file_service.dart';
import 'package:maker_hub/features/projects/domain/models/board_type.dart';
import 'package:maker_hub/features/projects/domain/models/code_snippet.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';
import 'package:maker_hub/features/projects/domain/models/project.dart';
import 'package:maker_hub/features/projects/domain/models/project_export_bundle.dart';
import 'package:maker_hub/features/projects/domain/services/project_export_codec.dart';

import 'support/test_app.dart';

void main() {
  final project = Project(
    id: 'original-project',
    name: 'Workshop controller',
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 2),
    boardType: BoardType.esp32,
    connectionProfile: const ConnectionProfile(
      type: ConnectionType.wifiTcp,
      address: '192.168.1.4',
      port: 8080,
      credentials: {'password': 'export-secret'},
    ),
  );
  final snippet = CodeSnippet(
    id: 'original-snippet',
    title: 'Blink',
    language: 'cpp',
    content: 'void setup() {}',
    projectId: project.id,
  );
  final bundle = ProjectExportBundle(
    schemaVersion: ProjectExportCodec.currentSchemaVersion,
    project: project,
    codeSnippets: [snippet],
  );

  test('credentials are excluded unless explicitly enabled', () {
    const codec = ProjectExportCodec();
    final privateExport = codec.encode(bundle, includeCredentials: false);
    final includedExport = codec.encode(bundle, includeCredentials: true);

    expect(privateExport, isNot(contains('export-secret')));
    expect(includedExport, contains('export-secret'));
    final decoded = codec.decode(privateExport);
    expect(decoded, isA<Success<ProjectExportBundle>>());
    expect(
      (decoded as Success<ProjectExportBundle>)
          .value
          .project
          .connectionProfile
          ?.credentials,
      isEmpty,
    );
  });

  test('malformed, future, and unmigratable project files are rejected', () {
    const codec = ProjectExportCodec();
    expect(codec.decode('{broken'), isA<FailureResult<ProjectExportBundle>>());
    expect(
      codec.decode('{"schemaVersion": 99}'),
      isA<FailureResult<ProjectExportBundle>>(),
    );
    expect(
      codec.decode('{"schemaVersion": 0}'),
      isA<FailureResult<ProjectExportBundle>>(),
    );
  });

  test('registered schema migration advances one version', () {
    final oldBundle = Map<String, Object?>.from(bundle.toJson())
      ..['schemaVersion'] = 0;
    final codec = ProjectExportCodec(
      migrations: {
        0: (document) => {...document, 'schemaVersion': 1},
      },
    );

    expect(
      codec.decode(jsonEncode(oldBundle)),
      isA<Success<ProjectExportBundle>>(),
    );
  });

  test('import gives projects and snippets fresh IDs', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final credentialStore = TestCredentialStore();
    final projects = DriftProjectRepository(
      database: database,
      credentialStore: credentialStore,
    );
    final snippets = DriftCodeSnippetRepository(database: database);
    const codec = ProjectExportCodec();
    final encoded = codec.encode(bundle, includeCredentials: true);
    final service = ProjectFileService(
      projectRepository: projects,
      codeSnippetRepository: snippets,
      codec: codec,
      filePicker: _StaticJsonPicker(Uint8List.fromList(utf8.encode(encoded))),
    );

    try {
      final result = await service.importProject();
      expect(result, isA<Success<Project?>>());
      final imported = (result as Success<Project?>).value!;
      expect(imported.id, isNot(project.id));
      expect(
        imported.connectionProfile?.credentials['password'],
        'export-secret',
      );
      final importedSnippet =
          (await snippets.watchByProject(imported.id).first).single;
      expect(importedSnippet.id, isNot(snippet.id));
      expect(importedSnippet.projectId, imported.id);
    } finally {
      await database.close();
    }
  });

  test(
    'export shares versioned JSON and includes secrets only by opt-in',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'maker_hub_export_test_',
      );
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final projects = DriftProjectRepository(
        database: database,
        credentialStore: TestCredentialStore(),
      );
      final snippets = DriftCodeSnippetRepository(database: database);
      final shareSheet = _RecordingShareSheet();
      final service = ProjectFileService(
        projectRepository: projects,
        codeSnippetRepository: snippets,
        codec: const ProjectExportCodec(),
        shareSheet: shareSheet,
        temporaryDirectoryProvider: () async => directory,
      );

      try {
        await projects.create(project);
        await snippets.create(snippet);

        expect(
          await service.exportProject(project.id, includeCredentials: false),
          ProjectShareStatus.shared,
        );
        final privateContent = await File(shareSheet.paths.last).readAsString();
        expect(privateContent, contains('"schemaVersion": 1'));
        expect(privateContent, contains('"title": "Blink"'));
        expect(privateContent, isNot(contains('export-secret')));

        await service.exportProject(project.id, includeCredentials: true);
        final includedContent = await File(shareSheet.paths.last)
            .readAsString();
        expect(includedContent, contains('export-secret'));
      } finally {
        await database.close();
        await directory.delete(recursive: true);
      }
    },
  );
}

class _StaticJsonPicker implements ProjectJsonFilePicker {
  const _StaticJsonPicker(this.bytes);

  final Uint8List bytes;

  @override
  Future<Uint8List?> pickJsonFile() async => bytes;
}

class _RecordingShareSheet implements ProjectShareSheet {
  final paths = <String>[];

  @override
  Future<ProjectShareStatus> shareJsonFile({
    required String path,
    required String title,
  }) async {
    paths.add(path);
    return ProjectShareStatus.shared;
  }
}
