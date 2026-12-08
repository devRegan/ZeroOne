import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/projects/data/database/app_database.dart';
import 'package:maker_hub/features/projects/data/repositories/drift_code_snippet_repository.dart';
import 'package:maker_hub/features/projects/data/repositories/drift_project_repository.dart';
import 'package:maker_hub/features/projects/domain/models/board_type.dart';
import 'package:maker_hub/features/projects/domain/models/code_snippet.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';
import 'package:maker_hub/features/projects/domain/models/project.dart';

import 'support/test_app.dart';

void main() {
  late Directory directory;
  late AppDatabase database;
  late TestCredentialStore credentialStore;
  late DriftProjectRepository projects;
  late DriftCodeSnippetRepository snippets;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('maker_hub_test_');
    database = AppDatabase.forTesting(
      NativeDatabase(File('${directory.path}/maker_hub.sqlite')),
    );
    credentialStore = TestCredentialStore();
    projects = DriftProjectRepository(
      database: database,
      credentialStore: credentialStore,
    );
    snippets = DriftCodeSnippetRepository(database: database);
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  test(
    'project CRUD, duplication, undo, and restart keep secrets out of SQL',
    () async {
      final now = DateTime.utc(2026, 1, 2);
      final project = Project(
        id: 'project-1',
        name: 'Workshop monitor',
        createdAt: now,
        updatedAt: now,
        boardType: BoardType.esp32,
        connectionProfile: const ConnectionProfile(
          type: ConnectionType.mqtt,
          address: 'broker.local',
          credentials: {'password': 'private-token'},
        ),
      );
      final snippet = CodeSnippet(
        id: 'snippet-1',
        title: 'Read sensor',
        language: 'cpp',
        content: 'void setup() {}',
        board: BoardType.esp32,
        projectId: project.id,
      );

      await projects.create(project);
      await snippets.create(snippet);

      final rawRow = await database.select(database.projectEntries).getSingle();
      expect(rawRow.payload, isNot(contains('private-token')));
      expect(await credentialStore.read(project.id), {
        'password': 'private-token',
      });

      final updated = project.copyWith(
        description: 'Updated project',
        updatedAt: now.add(const Duration(minutes: 1)),
      );
      await projects.update(updated);
      expect(
        (await projects.findById(project.id))?.description,
        'Updated project',
      );
      final updatedSnippet = snippet.copyWith(title: 'Temperature reading');
      await snippets.update(updatedSnippet);
      expect(
        (await snippets.findById(snippet.id))?.title,
        'Temperature reading',
      );
      final duplicateSnippet = await snippets.duplicate(snippet.id);
      expect(duplicateSnippet.id, isNot(snippet.id));
      await snippets.delete(duplicateSnippet.id);
      expect(await snippets.findById(duplicateSnippet.id), isNull);

      final duplicate = await projects.duplicate(project.id);
      expect(duplicate.id, isNot(project.id));
      expect(duplicate.name, 'Workshop monitor (copy)');
      expect(
        (await snippets.watchByProject(duplicate.id).first).single.content,
        snippet.content,
      );

      final deleted = await projects.delete(project.id);
      expect(deleted, isNotNull);
      expect(await projects.findById(project.id), isNull);
      expect(await credentialStore.read(project.id), isEmpty);
      await projects.restore(deleted!);

      await database.close();
      database = AppDatabase.forTesting(
        NativeDatabase(File('${directory.path}/maker_hub.sqlite')),
      );
      projects = DriftProjectRepository(
        database: database,
        credentialStore: credentialStore,
      );
      snippets = DriftCodeSnippetRepository(database: database);

      final restored = await projects.findById(project.id);
      expect(restored?.description, 'Updated project');
      expect(
        restored?.connectionProfile?.credentials['password'],
        'private-token',
      );
      expect(
        (await snippets.watchByProject(project.id).first).single.id,
        snippet.id,
      );
    },
  );
}
