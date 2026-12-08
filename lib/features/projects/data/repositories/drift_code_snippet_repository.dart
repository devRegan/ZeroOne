import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/code_snippet.dart';
import '../../domain/repositories/code_snippet_repository.dart';
import '../database/app_database.dart';

class DriftCodeSnippetRepository implements CodeSnippetRepository {
  DriftCodeSnippetRepository({
    required this.database,
    this.uuid = const Uuid(),
  });

  final AppDatabase database;
  final Uuid uuid;

  @override
  Future<List<CodeSnippet>> getAll() async {
    final query = database.select(database.codeSnippetEntries)
      ..orderBy([(snippet) => OrderingTerm.asc(snippet.title)]);
    final rows = await query.get();
    return rows.map(_decodeCodeSnippet).toList(growable: false);
  }

  @override
  Stream<List<CodeSnippet>> watchByProject(String projectId) {
    final query = database.select(database.codeSnippetEntries)
      ..where((snippet) => snippet.projectId.equals(projectId))
      ..orderBy([(snippet) => OrderingTerm.asc(snippet.title)]);
    return query.watch().map(
      (rows) => rows.map(_decodeCodeSnippet).toList(growable: false),
    );
  }

  @override
  Future<CodeSnippet?> findById(String id) async {
    final row = await (database.select(
      database.codeSnippetEntries,
    )..where((snippet) => snippet.id.equals(id))).getSingleOrNull();
    return row == null ? null : _decodeCodeSnippet(row);
  }

  @override
  Future<void> create(CodeSnippet codeSnippet) async {
    await database
        .into(database.codeSnippetEntries)
        .insert(_snippetCompanion(codeSnippet));
  }

  @override
  Future<void> update(CodeSnippet codeSnippet) async {
    final changed =
        await (database.update(database.codeSnippetEntries)
              ..where((snippet) => snippet.id.equals(codeSnippet.id)))
            .write(_snippetCompanion(codeSnippet));
    if (changed != 1) {
      throw StateError('Code snippet "${codeSnippet.id}" does not exist.');
    }
  }

  @override
  Future<void> delete(String id) async {
    await (database.delete(
      database.codeSnippetEntries,
    )..where((snippet) => snippet.id.equals(id))).go();
  }

  @override
  Future<CodeSnippet> duplicate(String id) async {
    final source = await findById(id);
    if (source == null) {
      throw StateError('Code snippet "$id" does not exist.');
    }
    final duplicate = source.copyWith(
      id: uuid.v4(),
      title: '${source.title} (copy)',
    );
    await create(duplicate);
    return duplicate;
  }

  CodeSnippetEntriesCompanion _snippetCompanion(CodeSnippet snippet) {
    return CodeSnippetEntriesCompanion(
      id: Value(snippet.id),
      projectId: Value(snippet.projectId),
      title: Value(snippet.title),
      payload: Value(jsonEncode(snippet.toJson())),
    );
  }

  CodeSnippet _decodeCodeSnippet(CodeSnippetEntry row) {
    final Object? decoded = jsonDecode(row.payload);
    if (decoded is! Map) {
      throw const FormatException('Stored code snippet data is invalid.');
    }
    return CodeSnippet.fromJson(Map<String, dynamic>.from(decoded));
  }
}
