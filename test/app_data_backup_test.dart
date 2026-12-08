import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/app/providers/app_settings_provider.dart';
import 'package:maker_hub/features/projects/data/database/app_database.dart'
    hide SensorSample;
import 'package:maker_hub/features/projects/data/repositories/drift_code_snippet_repository.dart';
import 'package:maker_hub/features/projects/data/repositories/drift_project_repository.dart';
import 'package:maker_hub/features/projects/data/services/app_data_backup_service.dart';
import 'package:maker_hub/features/projects/domain/models/board_type.dart';
import 'package:maker_hub/features/projects/domain/models/code_snippet.dart';
import 'package:maker_hub/features/projects/domain/models/connection_profile.dart';
import 'package:maker_hub/features/projects/domain/models/connection_type.dart';
import 'package:maker_hub/features/projects/domain/models/project.dart';
import 'package:maker_hub/features/projects/domain/repositories/credential_store.dart';
import 'package:maker_hub/features/sensor_monitor/data/sensor_session_repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase database;
  late _MemoryCredentialStore credentials;
  late DriftProjectRepository projects;
  late DriftCodeSnippetRepository snippets;
  late SensorSessionRepository sensorSessions;
  late AppDataBackupService backupService;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    credentials = _MemoryCredentialStore();
    projects = DriftProjectRepository(
      database: database,
      credentialStore: credentials,
    );
    snippets = DriftCodeSnippetRepository(database: database);
    sensorSessions = SensorSessionRepository(database: database);
    backupService = AppDataBackupService(
      database: database,
      projectRepository: projects,
      codeSnippetRepository: snippets,
      sensorSessionRepository: sensorSessions,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'backup restores projects, code, sensor logs, and settings sans secrets',
    () async {
      final now = DateTime.utc(2026, 12, 8);
      final project = Project(
        id: 'project-original',
        name: 'Workshop controller',
        createdAt: now,
        updatedAt: now,
        boardType: BoardType.esp32,
        connectionProfile: const ConnectionProfile(
          type: ConnectionType.mqtt,
          credentials: {'password': 'private-password'},
        ),
      );
      await projects.create(project);
      await snippets.create(
        CodeSnippet(
          id: 'snippet-original',
          title: 'Controller source',
          language: 'cpp',
          content: 'void setup() {}',
          projectId: project.id,
        ),
      );
      final session = await sensorSessions.startSession(
        projectId: project.id,
        name: 'Test run',
        bindings: const ['temperature'],
        startedAt: now,
      );
      await sensorSessions.insertSamples([
        SensorSample(
          sessionId: session.id,
          name: 'temperature',
          value: 21.5,
          unit: 'C',
          timestamp: now,
        ),
      ]);

      final settings = const AppSettings(
        unitSystem: 'imperial',
        heartbeatEnabled: true,
      );
      final backup = await backupService.createBackup(
        settings: settings,
        themeMode: ThemeMode.light,
      );
      expect(utf8.decode(backup), isNot(contains('private-password')));

      final restored = await backupService.restoreBackup(backup);

      expect(restored.settings.toJson(), settings.toJson());
      expect(restored.themeMode, ThemeMode.light);
      final allProjects = await projects.watchAll().first;
      expect(allProjects, hasLength(2));
      final restoredProject = allProjects.singleWhere(
        (entry) => entry.id != project.id,
      );
      expect(
        (await snippets.watchByProject(restoredProject.id).first)
            .single
            .content,
        'void setup() {}',
      );
      final restoredSessions = await sensorSessions.findSessions(
        restoredProject.id,
      );
      expect(restoredSessions, hasLength(1));
      final restoredSamples = await sensorSessions.findSamples(
        restoredSessions.single.id,
      );
      expect(restoredSamples.single.value, 21.5);
    },
  );
}

class _MemoryCredentialStore implements CredentialStore {
  final Map<String, Map<String, String>> _values = {};

  @override
  Future<Map<String, String>> read(String projectId) async =>
      Map.unmodifiable(_values[projectId] ?? const {});

  @override
  Future<void> write(String projectId, Map<String, String> credentials) async {
    if (credentials.isEmpty) {
      _values.remove(projectId);
    } else {
      _values[projectId] = Map.of(credentials);
    }
  }

  @override
  Future<void> delete(String projectId) async {
    _values.remove(projectId);
  }
}
