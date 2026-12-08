import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/projects/data/database/app_database.dart'
    show AppDatabase, ProjectEntriesCompanion;
import 'package:maker_hub/features/sensor_monitor/data/sensor_session_export.dart';
import 'package:maker_hub/features/sensor_monitor/data/sensor_session_repository.dart';

void main() {
  late AppDatabase database;
  late SensorSessionRepository repository;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    await database
        .into(database.projectEntries)
        .insert(
          ProjectEntriesCompanion.insert(
            id: 'project-a',
            name: 'Distance project',
            createdAtMicros: 0,
            updatedAtMicros: 0,
            payload: '{}',
          ),
        );
    repository = SensorSessionRepository(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('sessions and samples persist, order, and filter by project', () async {
    final startedAt = DateTime.utc(2026, 12, 6, 12);
    final session = await repository.startSession(
      projectId: 'project-a',
      name: 'Distance test',
      bindings: ['distance_cm', 'temperature'],
      startedAt: startedAt,
    );
    final later = startedAt.add(const Duration(milliseconds: 250));
    await repository.insertSamples([
      SensorSample(
        sessionId: session.id,
        name: 'distance_cm',
        value: 42.5,
        unit: 'cm',
        timestamp: later,
      ),
      SensorSample(
        sessionId: session.id,
        name: 'distance_cm',
        value: 41.0,
        unit: 'cm',
        timestamp: startedAt,
      ),
    ]);
    await repository.finishSession(
      session.id,
      endedAt: startedAt.add(const Duration(seconds: 1)),
    );

    final sessions = await repository.findSessions('project-a');
    final samples = await repository.findSamples(session.id);
    expect(sessions, hasLength(1));
    expect(sessions.single.bindings, ['distance_cm', 'temperature']);
    expect(
      sessions.single.endedAt,
      startedAt.add(const Duration(seconds: 1)).toLocal(),
    );
    expect(await repository.findSessions('another-project'), isEmpty);
    expect(samples.map((sample) => sample.value), [41.0, 42.5]);
    expect(samples.first.timestamp, startedAt.toLocal());
  });

  test('rejects sessions without bindings and non-finite samples', () async {
    await expectLater(
      repository.startSession(
        projectId: 'project-a',
        name: 'Invalid',
        bindings: const [],
      ),
      throwsArgumentError,
    );
    final session = await repository.startSession(
      projectId: 'project-a',
      name: 'Distance test',
      bindings: ['distance_cm'],
    );
    await expectLater(
      repository.insertSamples([
        SensorSample(
          sessionId: session.id,
          name: 'distance_cm',
          value: double.nan,
          unit: 'cm',
          timestamp: DateTime.now(),
        ),
      ]),
      throwsArgumentError,
    );
  });

  test('upgrades a version 1 database with sensor tables', () async {
    await database.close();
    database = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (connection) {
          connection.execute('''
            CREATE TABLE project_entries (
              id TEXT NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              created_at_micros INTEGER NOT NULL,
              updated_at_micros INTEGER NOT NULL,
              payload TEXT NOT NULL
            )
          ''');
          connection.execute('''
            CREATE TABLE code_snippet_entries (
              id TEXT NOT NULL PRIMARY KEY,
              project_id TEXT NULL REFERENCES project_entries(id)
                ON DELETE CASCADE,
              title TEXT NOT NULL,
              payload TEXT NOT NULL
            )
          ''');
          connection.execute('PRAGMA user_version = 1');
        },
      ),
    );

    expect(await database.select(database.sensorSessions).get(), isEmpty);
    expect(await database.select(database.sensorSamples).get(), isEmpty);
  });

  test('CSV and JSON exports preserve values and escape text fields', () {
    final sample = SensorSample(
      sessionId: 'session',
      name: 'distance,"front"',
      value: 12.5,
      unit: 'cm',
      timestamp: DateTime.utc(2026, 12, 6, 12),
    );

    final csv = SensorSessionExport.csv([sample]);
    final json = jsonDecode(SensorSessionExport.json([sample])) as List;

    expect(csv, contains('"distance,""front"""'));
    expect(csv, contains(',12.5,"cm"'));
    expect(json.single, {
      'timestamp': '2026-12-06T12:00:00.000Z',
      'name': 'distance,"front"',
      'value': 12.5,
      'unit': 'cm',
    });
  });
}
