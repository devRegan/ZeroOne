import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../models/project.dart';
import '../models/project_export_bundle.dart';

typedef ProjectExportMigration = Map<String, Object?> Function(
  Map<String, Object?> document,
);

class ProjectExportCodec {
  const ProjectExportCodec({this.migrations = const {}});

  static const currentSchemaVersion = 1;
  static const maxImportBytes = 5 * 1024 * 1024;

  final Map<int, ProjectExportMigration> migrations;

  String encode(
    ProjectExportBundle bundle, {
    required bool includeCredentials,
  }) {
    final project = includeCredentials
        ? bundle.project
        : _withoutCredentials(bundle.project);
    final versionedBundle = bundle.copyWith(
      schemaVersion: currentSchemaVersion,
      project: project,
    );
    return const JsonEncoder.withIndent('  ').convert(versionedBundle.toJson());
  }

  Result<ProjectExportBundle> decode(String source) {
    try {
      final Object? decoded = jsonDecode(source);
      if (decoded is! Map) {
        return _invalid('The import must contain a JSON object.');
      }

      final document = <String, Object?>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        if (key is! String) {
          return _invalid('The import contains a non-string property name.');
        }
        document[key] = entry.value;
      }

      final schemaVersion = document['schemaVersion'];
      if (schemaVersion is! int) {
        return _invalid('The import is missing an integer schemaVersion.');
      }
      if (schemaVersion > currentSchemaVersion) {
        return _invalid(
          'This project was exported by a newer ZeroOne version.',
        );
      }

      var version = schemaVersion;
      var migratedDocument = document;
      while (version < currentSchemaVersion) {
        final migration = migrations[version];
        if (migration == null) {
          return _invalid('No project import migration exists from v$version.');
        }
        migratedDocument = migration(migratedDocument);
        final nextVersion = migratedDocument['schemaVersion'];
        if (nextVersion is! int || nextVersion != version + 1) {
          return _invalid(
            'The project import migration from v$version was invalid.',
          );
        }
        version = nextVersion;
      }

      final bundle = ProjectExportBundle.fromJson(
        Map<String, dynamic>.from(migratedDocument),
      );
      final validationMessage = _validate(bundle);
      if (validationMessage != null) {
        return _invalid(validationMessage);
      }
      return Success(bundle);
    } on FormatException catch (error, stackTrace) {
      return _invalid(
        'The selected file is not valid JSON.',
        cause: error,
        stackTrace: stackTrace,
      );
    } on TypeError catch (error, stackTrace) {
      return _invalid(
        'The project file contains fields with invalid types.',
        cause: error,
        stackTrace: stackTrace,
      );
    } on ArgumentError catch (error, stackTrace) {
      return _invalid(
        'The project file contains an unsupported value.',
        cause: error,
        stackTrace: stackTrace,
      );
    } on CheckedFromJsonException catch (error, stackTrace) {
      return _invalid(
        'The project file could not be decoded.',
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  Project _withoutCredentials(Project project) {
    final profile = project.connectionProfile;
    if (profile == null) {
      return project;
    }
    return project.copyWith(
      connectionProfile: profile.copyWith(credentials: const {}),
    );
  }

  String? _validate(ProjectExportBundle bundle) {
    final project = bundle.project;
    if (project.id.trim().isEmpty) {
      return 'The project ID cannot be empty.';
    }
    if (project.name.trim().isEmpty || project.name.trim().length > 100) {
      return 'The project name must contain 1 to 100 characters.';
    }
    final profile = project.connectionProfile;
    if (profile?.port case final port? when port < 1 || port > 65535) {
      return 'The connection port must be between 1 and 65535.';
    }
    if (profile?.baudRate case final baudRate? when baudRate < 1) {
      return 'The connection baud rate must be positive.';
    }
    for (final widget in project.dashboardLayout.widgets) {
      if (widget.id.trim().isEmpty || widget.type.trim().isEmpty) {
        return 'Dashboard widget IDs and types cannot be empty.';
      }
      if (widget.order < 0) {
        return 'Dashboard widget order cannot be negative.';
      }
    }
    for (final snippet in bundle.codeSnippets) {
      if (snippet.id.trim().isEmpty || snippet.title.trim().isEmpty) {
        return 'Code snippet IDs and titles cannot be empty.';
      }
      if (snippet.projectId != null && snippet.projectId != project.id) {
        return 'A code snippet belongs to a different project.';
      }
    }
    return null;
  }

  FailureResult<ProjectExportBundle> _invalid(
    String message, {
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return FailureResult(
      Failure(
        message: message,
        kind: FailureKind.validation,
        cause: cause,
        stackTrace: stackTrace,
      ),
    );
  }
}
