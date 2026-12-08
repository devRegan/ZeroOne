import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ProjectEntries extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get createdAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
  TextColumn get payload => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CodeSnippetEntries extends Table {
  TextColumn get id => text()();
  TextColumn get projectId => text().nullable().references(
    ProjectEntries,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get title => text()();
  TextColumn get payload => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SensorSessions extends Table {
  TextColumn get id => text()();
  TextColumn get projectId =>
      text().references(ProjectEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get startedAtMicros => integer()();
  IntColumn get endedAtMicros => integer().nullable()();
  TextColumn get bindings => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SensorSamples extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(SensorSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  RealColumn get value => real()();
  TextColumn get unit => text()();
  IntColumn get timestampMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [ProjectEntries, CodeSnippetEntries, SensorSessions, SensorSamples],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'maker_hub'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2 && to >= 2) {
        await migrator.createTable(sensorSessions);
        await migrator.createTable(sensorSamples);
      }
    },
  );
}
