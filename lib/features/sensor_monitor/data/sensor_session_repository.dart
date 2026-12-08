import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../projects/data/database/app_database.dart' as db_schema;

class SensorSession {
  const SensorSession({
    required this.id,
    required this.projectId,
    required this.name,
    required this.startedAt,
    required this.bindings,
    this.endedAt,
  });

  final String id;
  final String projectId;
  final String name;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<String> bindings;
}

class SensorSample {
  const SensorSample({
    required this.sessionId,
    required this.name,
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  final String sessionId;
  final String name;
  final double value;
  final String unit;
  final DateTime timestamp;
}

class SensorSessionRepository {
  SensorSessionRepository({required this.database, this.uuid = const Uuid()});

  final db_schema.AppDatabase database;
  final Uuid uuid;

  Future<SensorSession> startSession({
    required String projectId,
    required String name,
    required List<String> bindings,
    DateTime? startedAt,
  }) async {
    if (projectId.trim().isEmpty) {
      throw ArgumentError.value(projectId, 'projectId', 'Cannot be empty.');
    }
    if (bindings.isEmpty || bindings.any((binding) => binding.trim().isEmpty)) {
      throw ArgumentError.value(
        bindings,
        'bindings',
        'At least one valid data binding is required.',
      );
    }
    final session = SensorSession(
      id: uuid.v4(),
      projectId: projectId,
      name: name,
      startedAt: startedAt ?? DateTime.now(),
      bindings: List.unmodifiable(bindings.toSet()),
    );
    await database
        .into(database.sensorSessions)
        .insert(
          db_schema.SensorSessionsCompanion.insert(
            id: session.id,
            projectId: session.projectId,
            name: session.name,
            startedAtMicros: session.startedAt.toUtc().microsecondsSinceEpoch,
            bindings: jsonEncode(session.bindings),
          ),
        );
    return session;
  }

  Future<void> finishSession(String sessionId, {DateTime? endedAt}) async {
    final changed =
        await (database.update(
          database.sensorSessions,
        )..where((session) => session.id.equals(sessionId))).write(
          db_schema.SensorSessionsCompanion(
            endedAtMicros: Value(
              (endedAt ?? DateTime.now()).toUtc().microsecondsSinceEpoch,
            ),
          ),
        );
    if (changed != 1) {
      throw StateError('Sensor session "$sessionId" does not exist.');
    }
  }

  Future<void> insertSamples(List<SensorSample> samples) async {
    if (samples.isEmpty) return;
    for (final sample in samples) {
      if (!sample.value.isFinite) {
        throw ArgumentError.value(sample.value, 'samples', 'Must be finite.');
      }
    }
    await database.batch((batch) {
      batch.insertAll(
        database.sensorSamples,
        samples
            .map(
              (sample) => db_schema.SensorSamplesCompanion.insert(
                id: uuid.v4(),
                sessionId: sample.sessionId,
                name: sample.name,
                value: sample.value,
                unit: sample.unit,
                timestampMicros: sample.timestamp
                    .toUtc()
                    .microsecondsSinceEpoch,
              ),
            )
            .toList(growable: false),
      );
    });
  }

  Future<List<SensorSession>> findSessions(String projectId) async {
    final rows =
        await (database.select(database.sensorSessions)
              ..where((session) => session.projectId.equals(projectId))
              ..orderBy([
                (session) => OrderingTerm.desc(session.startedAtMicros),
              ]))
            .get();
    return rows.map(_toSession).toList(growable: false);
  }

  Future<List<SensorSample>> findSamples(String sessionId) async {
    final rows =
        await (database.select(database.sensorSamples)
              ..where((sample) => sample.sessionId.equals(sessionId))
              ..orderBy([
                (sample) => OrderingTerm.asc(sample.timestampMicros),
                (sample) => OrderingTerm.asc(sample.name),
              ]))
            .get();
    return rows
        .map(
          (row) => SensorSample(
            sessionId: row.sessionId,
            name: row.name,
            value: row.value,
            unit: row.unit,
            timestamp: DateTime.fromMicrosecondsSinceEpoch(
              row.timestampMicros,
              isUtc: true,
            ).toLocal(),
          ),
        )
        .toList(growable: false);
  }

  Future<void> purgeBefore(DateTime cutoff) async {
    final expiredSessions =
        await (database.select(database.sensorSessions)..where(
              (session) => session.startedAtMicros.isSmallerThanValue(
                cutoff.toUtc().microsecondsSinceEpoch,
              ),
            ))
            .get();
    if (expiredSessions.isEmpty) return;
    final expiredIds = expiredSessions.map((session) => session.id).toList();
    await database.transaction(() async {
      await (database.delete(
        database.sensorSamples,
      )..where((sample) => sample.sessionId.isIn(expiredIds))).go();
      await (database.delete(
        database.sensorSessions,
      )..where((session) => session.id.isIn(expiredIds))).go();
    });
  }

  SensorSession _toSession(db_schema.SensorSession row) {
    final decoded = jsonDecode(row.bindings);
    if (decoded is! List || decoded.any((entry) => entry is! String)) {
      throw const FormatException(
        'Stored sensor session bindings are invalid.',
      );
    }
    return SensorSession(
      id: row.id,
      projectId: row.projectId,
      name: row.name,
      startedAt: DateTime.fromMicrosecondsSinceEpoch(
        row.startedAtMicros,
        isUtc: true,
      ).toLocal(),
      endedAt: row.endedAtMicros == null
          ? null
          : DateTime.fromMicrosecondsSinceEpoch(
              row.endedAtMicros!,
              isUtc: true,
            ).toLocal(),
      bindings: List.unmodifiable(decoded.cast<String>()),
    );
  }
}
