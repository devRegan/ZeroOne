import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/providers/app_settings_provider.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../sensor_monitor/data/sensor_session_repository.dart';
import '../../domain/models/code_snippet.dart';
import '../../domain/models/project.dart';
import '../../domain/repositories/code_snippet_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../database/app_database.dart' hide SensorSample;

class RestoredAppData {
  const RestoredAppData({required this.settings, required this.themeMode});

  final AppSettings settings;
  final ThemeMode themeMode;
}

class AppDataBackupService {
  AppDataBackupService({
    required this.database,
    required this.projectRepository,
    required this.codeSnippetRepository,
    required this.sensorSessionRepository,
    this.uuid = const Uuid(),
  });

  static const maxBackupBytes = 50 * 1024 * 1024;
  static const schemaVersion = 1;

  final AppDatabase database;
  final ProjectRepository projectRepository;
  final CodeSnippetRepository codeSnippetRepository;
  final SensorSessionRepository sensorSessionRepository;
  final Uuid uuid;

  Future<ShareResult> shareBackup({
    required AppSettings settings,
    required ThemeMode themeMode,
  }) async {
    final bytes = await createBackup(settings: settings, themeMode: themeMode);
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}'
      'zeroone-backup-${DateTime.now().millisecondsSinceEpoch}.json',
    );
    await file.writeAsBytes(bytes, flush: true);
    try {
      return await SharePlus.instance.share(
        ShareParams(
          title: 'ZeroOne data backup',
          files: [XFile(file.path, mimeType: 'application/json')],
        ),
      );
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not open the data backup share sheet.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<List<int>> createBackup({
    required AppSettings settings,
    required ThemeMode themeMode,
  }) async {
    final projects = await projectRepository.watchAll().first;
    final snippets = await codeSnippetRepository.getAll();
    final sessions = await database.select(database.sensorSessions).get();
    final samples = await database.select(database.sensorSamples).get();
    final samplesBySession = <String, List<Map<String, Object?>>>{};
    for (final sample in samples) {
      samplesBySession.putIfAbsent(sample.sessionId, () => []).add({
        'name': sample.name,
        'value': sample.value,
        'unit': sample.unit,
        'timestampMicros': sample.timestampMicros,
      });
    }

    final document = <String, Object?>{
      'schemaVersion': schemaVersion,
      'themeMode': themeMode.name,
      'settings': settings.toJson(),
      'projects': [
        for (final project in projects) _withoutCredentials(project).toJson(),
      ],
      'codeSnippets': [for (final snippet in snippets) snippet.toJson()],
      'sensorSessions': [
        for (final session in sessions)
          {
            'projectId': session.projectId,
            'name': session.name,
            'startedAtMicros': session.startedAtMicros,
            'endedAtMicros': session.endedAtMicros,
            'bindings': jsonDecode(session.bindings),
            'samples': samplesBySession[session.id] ?? const [],
          },
      ],
    };
    final bytes = utf8.encode(
      const JsonEncoder.withIndent('  ').convert(document),
    );
    if (bytes.length > maxBackupBytes) {
      throw StateError('The backup exceeds the 50 MB size limit.');
    }
    return bytes;
  }

  Future<RestoredAppData> restoreBackup(List<int> bytes) async {
    if (bytes.length > maxBackupBytes) {
      throw const FormatException('Backups must be 50 MB or smaller.');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException catch (error, stackTrace) {
      appLogger.e(
        'The selected data backup is not valid JSON.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
    final document = _asMap(decoded, 'backup');
    if (document['schemaVersion'] != schemaVersion) {
      throw const FormatException('This backup version is not supported.');
    }
    final settings = AppSettings.fromJson(
      _asMap(document['settings'], 'settings'),
    );
    final themeMode = switch (document['themeMode']) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      'dark' => ThemeMode.dark,
      _ => throw const FormatException('The backup theme is invalid.'),
    };

    final rawProjects = _asList(document['projects'], 'projects');
    final projectsByOldId = <String, Project>{};
    for (final rawProject in rawProjects) {
      final project = Project.fromJson(
        Map<String, dynamic>.from(_asMap(rawProject, 'project')),
      );
      if (project.id.trim().isEmpty ||
          projectsByOldId.containsKey(project.id)) {
        throw const FormatException('The backup contains duplicate projects.');
      }
      projectsByOldId[project.id] = _withoutCredentials(project);
    }
    final projectIdMap = {
      for (final oldId in projectsByOldId.keys) oldId: uuid.v4(),
    };

    final snippetsByProject = <String, List<CodeSnippet>>{};
    final unlinkedSnippets = <CodeSnippet>[];
    for (final rawSnippet in _asList(
      document['codeSnippets'],
      'codeSnippets',
    )) {
      final snippet = CodeSnippet.fromJson(
        Map<String, dynamic>.from(_asMap(rawSnippet, 'code snippet')),
      );
      final oldProjectId = snippet.projectId;
      final newSnippet = snippet.copyWith(
        id: uuid.v4(),
        projectId: oldProjectId == null ? null : projectIdMap[oldProjectId],
      );
      if (oldProjectId == null) {
        unlinkedSnippets.add(newSnippet);
      } else {
        final newProjectId = projectIdMap[oldProjectId];
        if (newProjectId == null) {
          throw const FormatException(
            'A backup code snippet refers to a missing project.',
          );
        }
        snippetsByProject.putIfAbsent(newProjectId, () => []).add(newSnippet);
      }
    }

    for (final entry in projectsByOldId.entries) {
      final newProjectId = projectIdMap[entry.key]!;
      final project = _withoutCredentials(
        entry.value.copyWith(id: newProjectId),
      );
      await projectRepository.importBundle(
        project,
        snippetsByProject[newProjectId] ?? const [],
      );
    }
    for (final snippet in unlinkedSnippets) {
      await codeSnippetRepository.create(snippet);
    }

    for (final rawSession in _asList(
      document['sensorSessions'],
      'sensorSessions',
    )) {
      final session = _asMap(rawSession, 'sensor session');
      final oldProjectId = _string(session['projectId'], 'session projectId');
      final projectId = projectIdMap[oldProjectId];
      if (projectId == null) {
        throw const FormatException(
          'A backup sensor session refers to a missing project.',
        );
      }
      final bindings = _asList(session['bindings'], 'session bindings');
      if (bindings.any((binding) => binding is! String)) {
        throw const FormatException('Sensor session bindings are invalid.');
      }
      final startedAt = _dateFromMicros(
        session['startedAtMicros'],
        'session startedAtMicros',
      );
      final createdSession = await sensorSessionRepository.startSession(
        projectId: projectId,
        name: _string(session['name'], 'session name'),
        bindings: bindings.cast<String>(),
        startedAt: startedAt,
      );
      final endedAtMicros = session['endedAtMicros'];
      if (endedAtMicros != null) {
        await sensorSessionRepository.finishSession(
          createdSession.id,
          endedAt: _dateFromMicros(endedAtMicros, 'session endedAtMicros'),
        );
      }
      final restoredSamples = <SensorSample>[];
      for (final rawSample in _asList(session['samples'], 'session samples')) {
        final sample = _asMap(rawSample, 'sensor sample');
        final value = sample['value'];
        if (value is! num || !value.toDouble().isFinite) {
          throw const FormatException('A sensor sample value is invalid.');
        }
        restoredSamples.add(
          SensorSample(
            sessionId: createdSession.id,
            name: _string(sample['name'], 'sample name'),
            value: value.toDouble(),
            unit: _string(sample['unit'], 'sample unit'),
            timestamp: _dateFromMicros(
              sample['timestampMicros'],
              'sample timestampMicros',
            ),
          ),
        );
      }
      await sensorSessionRepository.insertSamples(restoredSamples);
    }
    return RestoredAppData(settings: settings, themeMode: themeMode);
  }

  Project _withoutCredentials(Project project) {
    final profile = project.connectionProfile;
    return profile == null
        ? project
        : project.copyWith(
            connectionProfile: profile.copyWith(credentials: const {}),
          );
  }

  Map<String, Object?> _asMap(Object? value, String field) {
    if (value is! Map || value.keys.any((key) => key is! String)) {
      throw FormatException('The backup $field must be an object.');
    }
    return Map<String, Object?>.from(value);
  }

  List<Object?> _asList(Object? value, String field) {
    if (value is! List) {
      throw FormatException('The backup $field must be a list.');
    }
    return value;
  }

  String _string(Object? value, String field) {
    if (value is! String) {
      throw FormatException('The backup $field must be text.');
    }
    return value;
  }

  DateTime _dateFromMicros(Object? value, String field) {
    if (value is! int) {
      throw FormatException('The backup $field must be an integer.');
    }
    return DateTime.fromMicrosecondsSinceEpoch(value, isUtc: true).toLocal();
  }
}
