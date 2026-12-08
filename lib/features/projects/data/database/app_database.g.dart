// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProjectEntriesTable extends ProjectEntries
    with TableInfo<$ProjectEntriesTable, ProjectEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    createdAtMicros,
    updatedAtMicros,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $ProjectEntriesTable createAlias(String alias) {
    return $ProjectEntriesTable(attachedDatabase, alias);
  }
}

class ProjectEntry extends DataClass implements Insertable<ProjectEntry> {
  final String id;
  final String name;
  final int createdAtMicros;
  final int updatedAtMicros;
  final String payload;
  const ProjectEntry({
    required this.id,
    required this.name,
    required this.createdAtMicros,
    required this.updatedAtMicros,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ProjectEntriesCompanion toCompanion(bool nullToAbsent) {
    return ProjectEntriesCompanion(
      id: Value(id),
      name: Value(name),
      createdAtMicros: Value(createdAtMicros),
      updatedAtMicros: Value(updatedAtMicros),
      payload: Value(payload),
    );
  }

  factory ProjectEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ProjectEntry copyWith({
    String? id,
    String? name,
    int? createdAtMicros,
    int? updatedAtMicros,
    String? payload,
  }) => ProjectEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    payload: payload ?? this.payload,
  );
  ProjectEntry copyWithCompanion(ProjectEntriesCompanion data) {
    return ProjectEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, createdAtMicros, updatedAtMicros, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAtMicros == this.createdAtMicros &&
          other.updatedAtMicros == this.updatedAtMicros &&
          other.payload == this.payload);
}

class ProjectEntriesCompanion extends UpdateCompanion<ProjectEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> createdAtMicros;
  final Value<int> updatedAtMicros;
  final Value<String> payload;
  final Value<int> rowid;
  const ProjectEntriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectEntriesCompanion.insert({
    required String id,
    required String name,
    required int createdAtMicros,
    required int updatedAtMicros,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtMicros = Value(createdAtMicros),
       updatedAtMicros = Value(updatedAtMicros),
       payload = Value(payload);
  static Insertable<ProjectEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? createdAtMicros,
    Expression<int>? updatedAtMicros,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? createdAtMicros,
    Value<int>? updatedAtMicros,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ProjectEntriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectEntriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CodeSnippetEntriesTable extends CodeSnippetEntries
    with TableInfo<$CodeSnippetEntriesTable, CodeSnippetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CodeSnippetEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES project_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, projectId, title, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'code_snippet_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CodeSnippetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CodeSnippetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CodeSnippetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CodeSnippetEntriesTable createAlias(String alias) {
    return $CodeSnippetEntriesTable(attachedDatabase, alias);
  }
}

class CodeSnippetEntry extends DataClass
    implements Insertable<CodeSnippetEntry> {
  final String id;
  final String? projectId;
  final String title;
  final String payload;
  const CodeSnippetEntry({
    required this.id,
    this.projectId,
    required this.title,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    map['title'] = Variable<String>(title);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CodeSnippetEntriesCompanion toCompanion(bool nullToAbsent) {
    return CodeSnippetEntriesCompanion(
      id: Value(id),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      title: Value(title),
      payload: Value(payload),
    );
  }

  factory CodeSnippetEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CodeSnippetEntry(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      title: serializer.fromJson<String>(json['title']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String?>(projectId),
      'title': serializer.toJson<String>(title),
      'payload': serializer.toJson<String>(payload),
    };
  }

  CodeSnippetEntry copyWith({
    String? id,
    Value<String?> projectId = const Value.absent(),
    String? title,
    String? payload,
  }) => CodeSnippetEntry(
    id: id ?? this.id,
    projectId: projectId.present ? projectId.value : this.projectId,
    title: title ?? this.title,
    payload: payload ?? this.payload,
  );
  CodeSnippetEntry copyWithCompanion(CodeSnippetEntriesCompanion data) {
    return CodeSnippetEntry(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      title: data.title.present ? data.title.value : this.title,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CodeSnippetEntry(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, title, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CodeSnippetEntry &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.title == this.title &&
          other.payload == this.payload);
}

class CodeSnippetEntriesCompanion extends UpdateCompanion<CodeSnippetEntry> {
  final Value<String> id;
  final Value<String?> projectId;
  final Value<String> title;
  final Value<String> payload;
  final Value<int> rowid;
  const CodeSnippetEntriesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.title = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CodeSnippetEntriesCompanion.insert({
    required String id,
    this.projectId = const Value.absent(),
    required String title,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       payload = Value(payload);
  static Insertable<CodeSnippetEntry> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? title,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (title != null) 'title': title,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CodeSnippetEntriesCompanion copyWith({
    Value<String>? id,
    Value<String?>? projectId,
    Value<String>? title,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CodeSnippetEntriesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CodeSnippetEntriesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SensorSessionsTable extends SensorSessions
    with TableInfo<$SensorSessionsTable, SensorSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SensorSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES project_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMicrosMeta = const VerificationMeta(
    'startedAtMicros',
  );
  @override
  late final GeneratedColumn<int> startedAtMicros = GeneratedColumn<int>(
    'started_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMicrosMeta = const VerificationMeta(
    'endedAtMicros',
  );
  @override
  late final GeneratedColumn<int> endedAtMicros = GeneratedColumn<int>(
    'ended_at_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bindingsMeta = const VerificationMeta(
    'bindings',
  );
  @override
  late final GeneratedColumn<String> bindings = GeneratedColumn<String>(
    'bindings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    name,
    startedAtMicros,
    endedAtMicros,
    bindings,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sensor_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SensorSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('started_at_micros')) {
      context.handle(
        _startedAtMicrosMeta,
        startedAtMicros.isAcceptableOrUnknown(
          data['started_at_micros']!,
          _startedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMicrosMeta);
    }
    if (data.containsKey('ended_at_micros')) {
      context.handle(
        _endedAtMicrosMeta,
        endedAtMicros.isAcceptableOrUnknown(
          data['ended_at_micros']!,
          _endedAtMicrosMeta,
        ),
      );
    }
    if (data.containsKey('bindings')) {
      context.handle(
        _bindingsMeta,
        bindings.isAcceptableOrUnknown(data['bindings']!, _bindingsMeta),
      );
    } else if (isInserting) {
      context.missing(_bindingsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SensorSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SensorSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_micros'],
      )!,
      endedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_micros'],
      ),
      bindings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bindings'],
      )!,
    );
  }

  @override
  $SensorSessionsTable createAlias(String alias) {
    return $SensorSessionsTable(attachedDatabase, alias);
  }
}

class SensorSession extends DataClass implements Insertable<SensorSession> {
  final String id;
  final String projectId;
  final String name;
  final int startedAtMicros;
  final int? endedAtMicros;
  final String bindings;
  const SensorSession({
    required this.id,
    required this.projectId,
    required this.name,
    required this.startedAtMicros,
    this.endedAtMicros,
    required this.bindings,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['name'] = Variable<String>(name);
    map['started_at_micros'] = Variable<int>(startedAtMicros);
    if (!nullToAbsent || endedAtMicros != null) {
      map['ended_at_micros'] = Variable<int>(endedAtMicros);
    }
    map['bindings'] = Variable<String>(bindings);
    return map;
  }

  SensorSessionsCompanion toCompanion(bool nullToAbsent) {
    return SensorSessionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      name: Value(name),
      startedAtMicros: Value(startedAtMicros),
      endedAtMicros: endedAtMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtMicros),
      bindings: Value(bindings),
    );
  }

  factory SensorSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SensorSession(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      name: serializer.fromJson<String>(json['name']),
      startedAtMicros: serializer.fromJson<int>(json['startedAtMicros']),
      endedAtMicros: serializer.fromJson<int?>(json['endedAtMicros']),
      bindings: serializer.fromJson<String>(json['bindings']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'name': serializer.toJson<String>(name),
      'startedAtMicros': serializer.toJson<int>(startedAtMicros),
      'endedAtMicros': serializer.toJson<int?>(endedAtMicros),
      'bindings': serializer.toJson<String>(bindings),
    };
  }

  SensorSession copyWith({
    String? id,
    String? projectId,
    String? name,
    int? startedAtMicros,
    Value<int?> endedAtMicros = const Value.absent(),
    String? bindings,
  }) => SensorSession(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    name: name ?? this.name,
    startedAtMicros: startedAtMicros ?? this.startedAtMicros,
    endedAtMicros: endedAtMicros.present
        ? endedAtMicros.value
        : this.endedAtMicros,
    bindings: bindings ?? this.bindings,
  );
  SensorSession copyWithCompanion(SensorSessionsCompanion data) {
    return SensorSession(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      name: data.name.present ? data.name.value : this.name,
      startedAtMicros: data.startedAtMicros.present
          ? data.startedAtMicros.value
          : this.startedAtMicros,
      endedAtMicros: data.endedAtMicros.present
          ? data.endedAtMicros.value
          : this.endedAtMicros,
      bindings: data.bindings.present ? data.bindings.value : this.bindings,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SensorSession(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('startedAtMicros: $startedAtMicros, ')
          ..write('endedAtMicros: $endedAtMicros, ')
          ..write('bindings: $bindings')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    name,
    startedAtMicros,
    endedAtMicros,
    bindings,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SensorSession &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.name == this.name &&
          other.startedAtMicros == this.startedAtMicros &&
          other.endedAtMicros == this.endedAtMicros &&
          other.bindings == this.bindings);
}

class SensorSessionsCompanion extends UpdateCompanion<SensorSession> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> name;
  final Value<int> startedAtMicros;
  final Value<int?> endedAtMicros;
  final Value<String> bindings;
  final Value<int> rowid;
  const SensorSessionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.name = const Value.absent(),
    this.startedAtMicros = const Value.absent(),
    this.endedAtMicros = const Value.absent(),
    this.bindings = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SensorSessionsCompanion.insert({
    required String id,
    required String projectId,
    required String name,
    required int startedAtMicros,
    this.endedAtMicros = const Value.absent(),
    required String bindings,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       name = Value(name),
       startedAtMicros = Value(startedAtMicros),
       bindings = Value(bindings);
  static Insertable<SensorSession> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? name,
    Expression<int>? startedAtMicros,
    Expression<int>? endedAtMicros,
    Expression<String>? bindings,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (name != null) 'name': name,
      if (startedAtMicros != null) 'started_at_micros': startedAtMicros,
      if (endedAtMicros != null) 'ended_at_micros': endedAtMicros,
      if (bindings != null) 'bindings': bindings,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SensorSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? name,
    Value<int>? startedAtMicros,
    Value<int?>? endedAtMicros,
    Value<String>? bindings,
    Value<int>? rowid,
  }) {
    return SensorSessionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      startedAtMicros: startedAtMicros ?? this.startedAtMicros,
      endedAtMicros: endedAtMicros ?? this.endedAtMicros,
      bindings: bindings ?? this.bindings,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startedAtMicros.present) {
      map['started_at_micros'] = Variable<int>(startedAtMicros.value);
    }
    if (endedAtMicros.present) {
      map['ended_at_micros'] = Variable<int>(endedAtMicros.value);
    }
    if (bindings.present) {
      map['bindings'] = Variable<String>(bindings.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SensorSessionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('name: $name, ')
          ..write('startedAtMicros: $startedAtMicros, ')
          ..write('endedAtMicros: $endedAtMicros, ')
          ..write('bindings: $bindings, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SensorSamplesTable extends SensorSamples
    with TableInfo<$SensorSamplesTable, SensorSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SensorSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sensor_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMicrosMeta = const VerificationMeta(
    'timestampMicros',
  );
  @override
  late final GeneratedColumn<int> timestampMicros = GeneratedColumn<int>(
    'timestamp_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    name,
    value,
    unit,
    timestampMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sensor_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<SensorSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('timestamp_micros')) {
      context.handle(
        _timestampMicrosMeta,
        timestampMicros.isAcceptableOrUnknown(
          data['timestamp_micros']!,
          _timestampMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timestampMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SensorSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SensorSample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      timestampMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp_micros'],
      )!,
    );
  }

  @override
  $SensorSamplesTable createAlias(String alias) {
    return $SensorSamplesTable(attachedDatabase, alias);
  }
}

class SensorSample extends DataClass implements Insertable<SensorSample> {
  final String id;
  final String sessionId;
  final String name;
  final double value;
  final String unit;
  final int timestampMicros;
  const SensorSample({
    required this.id,
    required this.sessionId,
    required this.name,
    required this.value,
    required this.unit,
    required this.timestampMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['name'] = Variable<String>(name);
    map['value'] = Variable<double>(value);
    map['unit'] = Variable<String>(unit);
    map['timestamp_micros'] = Variable<int>(timestampMicros);
    return map;
  }

  SensorSamplesCompanion toCompanion(bool nullToAbsent) {
    return SensorSamplesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      name: Value(name),
      value: Value(value),
      unit: Value(unit),
      timestampMicros: Value(timestampMicros),
    );
  }

  factory SensorSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SensorSample(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String>(json['unit']),
      timestampMicros: serializer.fromJson<int>(json['timestampMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String>(unit),
      'timestampMicros': serializer.toJson<int>(timestampMicros),
    };
  }

  SensorSample copyWith({
    String? id,
    String? sessionId,
    String? name,
    double? value,
    String? unit,
    int? timestampMicros,
  }) => SensorSample(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    name: name ?? this.name,
    value: value ?? this.value,
    unit: unit ?? this.unit,
    timestampMicros: timestampMicros ?? this.timestampMicros,
  );
  SensorSample copyWithCompanion(SensorSamplesCompanion data) {
    return SensorSample(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
      timestampMicros: data.timestampMicros.present
          ? data.timestampMicros.value
          : this.timestampMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SensorSample(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('timestampMicros: $timestampMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, name, value, unit, timestampMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SensorSample &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.name == this.name &&
          other.value == this.value &&
          other.unit == this.unit &&
          other.timestampMicros == this.timestampMicros);
}

class SensorSamplesCompanion extends UpdateCompanion<SensorSample> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> name;
  final Value<double> value;
  final Value<String> unit;
  final Value<int> timestampMicros;
  final Value<int> rowid;
  const SensorSamplesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
    this.timestampMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SensorSamplesCompanion.insert({
    required String id,
    required String sessionId,
    required String name,
    required double value,
    required String unit,
    required int timestampMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       name = Value(name),
       value = Value(value),
       unit = Value(unit),
       timestampMicros = Value(timestampMicros);
  static Insertable<SensorSample> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? name,
    Expression<double>? value,
    Expression<String>? unit,
    Expression<int>? timestampMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
      if (timestampMicros != null) 'timestamp_micros': timestampMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SensorSamplesCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? name,
    Value<double>? value,
    Value<String>? unit,
    Value<int>? timestampMicros,
    Value<int>? rowid,
  }) {
    return SensorSamplesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      name: name ?? this.name,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      timestampMicros: timestampMicros ?? this.timestampMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (timestampMicros.present) {
      map['timestamp_micros'] = Variable<int>(timestampMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SensorSamplesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('timestampMicros: $timestampMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProjectEntriesTable projectEntries = $ProjectEntriesTable(this);
  late final $CodeSnippetEntriesTable codeSnippetEntries =
      $CodeSnippetEntriesTable(this);
  late final $SensorSessionsTable sensorSessions = $SensorSessionsTable(this);
  late final $SensorSamplesTable sensorSamples = $SensorSamplesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    projectEntries,
    codeSnippetEntries,
    sensorSessions,
    sensorSamples,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'project_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('code_snippet_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'project_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sensor_sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sensor_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sensor_samples', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProjectEntriesTableCreateCompanionBuilder =
    ProjectEntriesCompanion Function({
      required String id,
      required String name,
      required int createdAtMicros,
      required int updatedAtMicros,
      required String payload,
      Value<int> rowid,
    });
typedef $$ProjectEntriesTableUpdateCompanionBuilder =
    ProjectEntriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> createdAtMicros,
      Value<int> updatedAtMicros,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$ProjectEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $ProjectEntriesTable, ProjectEntry> {
  $$ProjectEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CodeSnippetEntriesTable, List<CodeSnippetEntry>>
  _codeSnippetEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.codeSnippetEntries,
        aliasName: 'project_entries__id__code_snippet_entries__project_id',
      );

  $$CodeSnippetEntriesTableProcessedTableManager get codeSnippetEntriesRefs {
    final manager = $$CodeSnippetEntriesTableTableManager(
      $_db,
      $_db.codeSnippetEntries,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _codeSnippetEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SensorSessionsTable, List<SensorSession>>
  _sensorSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sensorSessions,
    aliasName: 'project_entries__id__sensor_sessions__project_id',
  );

  $$SensorSessionsTableProcessedTableManager get sensorSessionsRefs {
    final manager = $$SensorSessionsTableTableManager(
      $_db,
      $_db.sensorSessions,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sensorSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectEntriesTable> {
  $$ProjectEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> codeSnippetEntriesRefs(
    Expression<bool> Function($$CodeSnippetEntriesTableFilterComposer f) f,
  ) {
    final $$CodeSnippetEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.codeSnippetEntries,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CodeSnippetEntriesTableFilterComposer(
            $db: $db,
            $table: $db.codeSnippetEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sensorSessionsRefs(
    Expression<bool> Function($$SensorSessionsTableFilterComposer f) f,
  ) {
    final $$SensorSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sensorSessions,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensorSessionsTableFilterComposer(
            $db: $db,
            $table: $db.sensorSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectEntriesTable> {
  $$ProjectEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectEntriesTable> {
  $$ProjectEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  Expression<T> codeSnippetEntriesRefs<T extends Object>(
    Expression<T> Function($$CodeSnippetEntriesTableAnnotationComposer a) f,
  ) {
    final $$CodeSnippetEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.codeSnippetEntries,
          getReferencedColumn: (t) => t.projectId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CodeSnippetEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.codeSnippetEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sensorSessionsRefs<T extends Object>(
    Expression<T> Function($$SensorSessionsTableAnnotationComposer a) f,
  ) {
    final $$SensorSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sensorSessions,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensorSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sensorSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectEntriesTable,
          ProjectEntry,
          $$ProjectEntriesTableFilterComposer,
          $$ProjectEntriesTableOrderingComposer,
          $$ProjectEntriesTableAnnotationComposer,
          $$ProjectEntriesTableCreateCompanionBuilder,
          $$ProjectEntriesTableUpdateCompanionBuilder,
          (ProjectEntry, $$ProjectEntriesTableReferences),
          ProjectEntry,
          PrefetchHooks Function({
            bool codeSnippetEntriesRefs,
            bool sensorSessionsRefs,
          })
        > {
  $$ProjectEntriesTableTableManager(
    _$AppDatabase db,
    $ProjectEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectEntriesCompanion(
                id: id,
                name: name,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int createdAtMicros,
                required int updatedAtMicros,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => ProjectEntriesCompanion.insert(
                id: id,
                name: name,
                createdAtMicros: createdAtMicros,
                updatedAtMicros: updatedAtMicros,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectEntriesTable, ProjectEntry>(table),
                  $$ProjectEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({codeSnippetEntriesRefs = false, sensorSessionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (codeSnippetEntriesRefs) db.codeSnippetEntries,
                    if (sensorSessionsRefs) db.sensorSessions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (codeSnippetEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectEntry,
                          $ProjectEntriesTable,
                          CodeSnippetEntry,
                          $CodeSnippetEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectEntriesTableReferences
                              ._codeSnippetEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).codeSnippetEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (sensorSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectEntry,
                          $ProjectEntriesTable,
                          SensorSession,
                          $SensorSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectEntriesTableReferences
                              ._sensorSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).sensorSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProjectEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectEntriesTable,
      ProjectEntry,
      $$ProjectEntriesTableFilterComposer,
      $$ProjectEntriesTableOrderingComposer,
      $$ProjectEntriesTableAnnotationComposer,
      $$ProjectEntriesTableCreateCompanionBuilder,
      $$ProjectEntriesTableUpdateCompanionBuilder,
      (ProjectEntry, $$ProjectEntriesTableReferences),
      ProjectEntry,
      PrefetchHooks Function({
        bool codeSnippetEntriesRefs,
        bool sensorSessionsRefs,
      })
    >;
typedef $$CodeSnippetEntriesTableCreateCompanionBuilder =
    CodeSnippetEntriesCompanion Function({
      required String id,
      Value<String?> projectId,
      required String title,
      required String payload,
      Value<int> rowid,
    });
typedef $$CodeSnippetEntriesTableUpdateCompanionBuilder =
    CodeSnippetEntriesCompanion Function({
      Value<String> id,
      Value<String?> projectId,
      Value<String> title,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$CodeSnippetEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CodeSnippetEntriesTable,
          CodeSnippetEntry
        > {
  $$CodeSnippetEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectEntriesTable _projectIdTable(_$AppDatabase db) => db
      .projectEntries
      .createAlias('code_snippet_entries__project_id__project_entries__id');

  $$ProjectEntriesTableProcessedTableManager? get projectId {
    final $_column = $_itemColumn<String>('project_id');
    if ($_column == null) return null;
    final manager = $$ProjectEntriesTableTableManager(
      $_db,
      $_db.projectEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CodeSnippetEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CodeSnippetEntriesTable> {
  $$CodeSnippetEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectEntriesTableFilterComposer get projectId {
    final $$ProjectEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projectEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectEntriesTableFilterComposer(
            $db: $db,
            $table: $db.projectEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CodeSnippetEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CodeSnippetEntriesTable> {
  $$CodeSnippetEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectEntriesTableOrderingComposer get projectId {
    final $$ProjectEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projectEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.projectEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CodeSnippetEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CodeSnippetEntriesTable> {
  $$CodeSnippetEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$ProjectEntriesTableAnnotationComposer get projectId {
    final $$ProjectEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projectEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.projectEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CodeSnippetEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CodeSnippetEntriesTable,
          CodeSnippetEntry,
          $$CodeSnippetEntriesTableFilterComposer,
          $$CodeSnippetEntriesTableOrderingComposer,
          $$CodeSnippetEntriesTableAnnotationComposer,
          $$CodeSnippetEntriesTableCreateCompanionBuilder,
          $$CodeSnippetEntriesTableUpdateCompanionBuilder,
          (CodeSnippetEntry, $$CodeSnippetEntriesTableReferences),
          CodeSnippetEntry,
          PrefetchHooks Function({bool projectId})
        > {
  $$CodeSnippetEntriesTableTableManager(
    _$AppDatabase db,
    $CodeSnippetEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CodeSnippetEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CodeSnippetEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CodeSnippetEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CodeSnippetEntriesCompanion(
                id: id,
                projectId: projectId,
                title: title,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> projectId = const Value.absent(),
                required String title,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CodeSnippetEntriesCompanion.insert(
                id: id,
                projectId: projectId,
                title: title,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CodeSnippetEntriesTable, CodeSnippetEntry>(
                    table,
                  ),
                  $$CodeSnippetEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$CodeSnippetEntriesTableReferences
                            ._projectIdTable(db),
                        referencedColumn: $$CodeSnippetEntriesTableReferences
                            ._projectIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CodeSnippetEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CodeSnippetEntriesTable,
      CodeSnippetEntry,
      $$CodeSnippetEntriesTableFilterComposer,
      $$CodeSnippetEntriesTableOrderingComposer,
      $$CodeSnippetEntriesTableAnnotationComposer,
      $$CodeSnippetEntriesTableCreateCompanionBuilder,
      $$CodeSnippetEntriesTableUpdateCompanionBuilder,
      (CodeSnippetEntry, $$CodeSnippetEntriesTableReferences),
      CodeSnippetEntry,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$SensorSessionsTableCreateCompanionBuilder =
    SensorSessionsCompanion Function({
      required String id,
      required String projectId,
      required String name,
      required int startedAtMicros,
      Value<int?> endedAtMicros,
      required String bindings,
      Value<int> rowid,
    });
typedef $$SensorSessionsTableUpdateCompanionBuilder =
    SensorSessionsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> name,
      Value<int> startedAtMicros,
      Value<int?> endedAtMicros,
      Value<String> bindings,
      Value<int> rowid,
    });

final class $$SensorSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SensorSessionsTable, SensorSession> {
  $$SensorSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectEntriesTable _projectIdTable(_$AppDatabase db) => db
      .projectEntries
      .createAlias('sensor_sessions__project_id__project_entries__id');

  $$ProjectEntriesTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectEntriesTableTableManager(
      $_db,
      $_db.projectEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SensorSamplesTable, List<SensorSample>>
  _sensorSamplesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sensorSamples,
    aliasName: 'sensor_sessions__id__sensor_samples__session_id',
  );

  $$SensorSamplesTableProcessedTableManager get sensorSamplesRefs {
    final manager = $$SensorSamplesTableTableManager(
      $_db,
      $_db.sensorSamples,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sensorSamplesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SensorSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SensorSessionsTable> {
  $$SensorSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMicros => $composableBuilder(
    column: $table.startedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAtMicros => $composableBuilder(
    column: $table.endedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bindings => $composableBuilder(
    column: $table.bindings,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectEntriesTableFilterComposer get projectId {
    final $$ProjectEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projectEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectEntriesTableFilterComposer(
            $db: $db,
            $table: $db.projectEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sensorSamplesRefs(
    Expression<bool> Function($$SensorSamplesTableFilterComposer f) f,
  ) {
    final $$SensorSamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sensorSamples,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensorSamplesTableFilterComposer(
            $db: $db,
            $table: $db.sensorSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SensorSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SensorSessionsTable> {
  $$SensorSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMicros => $composableBuilder(
    column: $table.startedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtMicros => $composableBuilder(
    column: $table.endedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bindings => $composableBuilder(
    column: $table.bindings,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectEntriesTableOrderingComposer get projectId {
    final $$ProjectEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projectEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.projectEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SensorSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SensorSessionsTable> {
  $$SensorSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get startedAtMicros => $composableBuilder(
    column: $table.startedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endedAtMicros => $composableBuilder(
    column: $table.endedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bindings =>
      $composableBuilder(column: $table.bindings, builder: (column) => column);

  $$ProjectEntriesTableAnnotationComposer get projectId {
    final $$ProjectEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projectEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.projectEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sensorSamplesRefs<T extends Object>(
    Expression<T> Function($$SensorSamplesTableAnnotationComposer a) f,
  ) {
    final $$SensorSamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sensorSamples,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensorSamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.sensorSamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SensorSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SensorSessionsTable,
          SensorSession,
          $$SensorSessionsTableFilterComposer,
          $$SensorSessionsTableOrderingComposer,
          $$SensorSessionsTableAnnotationComposer,
          $$SensorSessionsTableCreateCompanionBuilder,
          $$SensorSessionsTableUpdateCompanionBuilder,
          (SensorSession, $$SensorSessionsTableReferences),
          SensorSession,
          PrefetchHooks Function({bool projectId, bool sensorSamplesRefs})
        > {
  $$SensorSessionsTableTableManager(
    _$AppDatabase db,
    $SensorSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SensorSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SensorSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SensorSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> startedAtMicros = const Value.absent(),
                Value<int?> endedAtMicros = const Value.absent(),
                Value<String> bindings = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SensorSessionsCompanion(
                id: id,
                projectId: projectId,
                name: name,
                startedAtMicros: startedAtMicros,
                endedAtMicros: endedAtMicros,
                bindings: bindings,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String name,
                required int startedAtMicros,
                Value<int?> endedAtMicros = const Value.absent(),
                required String bindings,
                Value<int> rowid = const Value.absent(),
              }) => SensorSessionsCompanion.insert(
                id: id,
                projectId: projectId,
                name: name,
                startedAtMicros: startedAtMicros,
                endedAtMicros: endedAtMicros,
                bindings: bindings,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SensorSessionsTable, SensorSession>(table),
                  $$SensorSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({projectId = false, sensorSamplesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sensorSamplesRefs) db.sensorSamples,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (projectId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.projectId,
                            referencedTable: $$SensorSessionsTableReferences
                                ._projectIdTable(db),
                            referencedColumn: $$SensorSessionsTableReferences
                                ._projectIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sensorSamplesRefs)
                        await $_getPrefetchedDataByColumns<
                          SensorSession,
                          $SensorSessionsTable,
                          SensorSample,
                          $SensorSamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SensorSessionsTableReferences
                              ._sensorSamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SensorSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sensorSamplesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SensorSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SensorSessionsTable,
      SensorSession,
      $$SensorSessionsTableFilterComposer,
      $$SensorSessionsTableOrderingComposer,
      $$SensorSessionsTableAnnotationComposer,
      $$SensorSessionsTableCreateCompanionBuilder,
      $$SensorSessionsTableUpdateCompanionBuilder,
      (SensorSession, $$SensorSessionsTableReferences),
      SensorSession,
      PrefetchHooks Function({bool projectId, bool sensorSamplesRefs})
    >;
typedef $$SensorSamplesTableCreateCompanionBuilder =
    SensorSamplesCompanion Function({
      required String id,
      required String sessionId,
      required String name,
      required double value,
      required String unit,
      required int timestampMicros,
      Value<int> rowid,
    });
typedef $$SensorSamplesTableUpdateCompanionBuilder =
    SensorSamplesCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> name,
      Value<double> value,
      Value<String> unit,
      Value<int> timestampMicros,
      Value<int> rowid,
    });

final class $$SensorSamplesTableReferences
    extends BaseReferences<_$AppDatabase, $SensorSamplesTable, SensorSample> {
  $$SensorSamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SensorSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .sensorSessions
      .createAlias('sensor_samples__session_id__sensor_sessions__id');

  $$SensorSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$SensorSessionsTableTableManager(
      $_db,
      $_db.sensorSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SensorSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $SensorSamplesTable> {
  $$SensorSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestampMicros => $composableBuilder(
    column: $table.timestampMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$SensorSessionsTableFilterComposer get sessionId {
    final $$SensorSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sensorSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensorSessionsTableFilterComposer(
            $db: $db,
            $table: $db.sensorSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SensorSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $SensorSamplesTable> {
  $$SensorSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestampMicros => $composableBuilder(
    column: $table.timestampMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$SensorSessionsTableOrderingComposer get sessionId {
    final $$SensorSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sensorSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensorSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sensorSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SensorSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SensorSamplesTable> {
  $$SensorSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get timestampMicros => $composableBuilder(
    column: $table.timestampMicros,
    builder: (column) => column,
  );

  $$SensorSessionsTableAnnotationComposer get sessionId {
    final $$SensorSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sensorSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensorSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sensorSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SensorSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SensorSamplesTable,
          SensorSample,
          $$SensorSamplesTableFilterComposer,
          $$SensorSamplesTableOrderingComposer,
          $$SensorSamplesTableAnnotationComposer,
          $$SensorSamplesTableCreateCompanionBuilder,
          $$SensorSamplesTableUpdateCompanionBuilder,
          (SensorSample, $$SensorSamplesTableReferences),
          SensorSample,
          PrefetchHooks Function({bool sessionId})
        > {
  $$SensorSamplesTableTableManager(_$AppDatabase db, $SensorSamplesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SensorSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SensorSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SensorSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> timestampMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SensorSamplesCompanion(
                id: id,
                sessionId: sessionId,
                name: name,
                value: value,
                unit: unit,
                timestampMicros: timestampMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String name,
                required double value,
                required String unit,
                required int timestampMicros,
                Value<int> rowid = const Value.absent(),
              }) => SensorSamplesCompanion.insert(
                id: id,
                sessionId: sessionId,
                name: name,
                value: value,
                unit: unit,
                timestampMicros: timestampMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SensorSamplesTable, SensorSample>(table),
                  $$SensorSamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SensorSamplesTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SensorSamplesTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SensorSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SensorSamplesTable,
      SensorSample,
      $$SensorSamplesTableFilterComposer,
      $$SensorSamplesTableOrderingComposer,
      $$SensorSamplesTableAnnotationComposer,
      $$SensorSamplesTableCreateCompanionBuilder,
      $$SensorSamplesTableUpdateCompanionBuilder,
      (SensorSample, $$SensorSamplesTableReferences),
      SensorSample,
      PrefetchHooks Function({bool sessionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProjectEntriesTableTableManager get projectEntries =>
      $$ProjectEntriesTableTableManager(_db, _db.projectEntries);
  $$CodeSnippetEntriesTableTableManager get codeSnippetEntries =>
      $$CodeSnippetEntriesTableTableManager(_db, _db.codeSnippetEntries);
  $$SensorSessionsTableTableManager get sensorSessions =>
      $$SensorSessionsTableTableManager(_db, _db.sensorSessions);
  $$SensorSamplesTableTableManager get sensorSamples =>
      $$SensorSamplesTableTableManager(_db, _db.sensorSamples);
}
