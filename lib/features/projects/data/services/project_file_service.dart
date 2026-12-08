import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/models/project.dart';
import '../../domain/models/project_export_bundle.dart';
import '../../domain/repositories/code_snippet_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/services/project_export_codec.dart';

abstract interface class ProjectJsonFilePicker {
  Future<Uint8List?> pickJsonFile();
}

abstract interface class ProjectShareSheet {
  Future<ProjectShareStatus> shareJsonFile({
    required String path,
    required String title,
  });
}

enum ProjectShareStatus { shared, dismissed, unavailable }

typedef TemporaryDirectoryProvider = Future<Directory> Function();

class PlatformProjectJsonFilePicker implements ProjectJsonFilePicker {
  const PlatformProjectJsonFilePicker();

  @override
  Future<Uint8List?> pickJsonFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) {
      return null;
    }

    final file = files.single;
    if (file.extension?.toLowerCase() != 'json') {
      throw const FormatException('Choose a project .json file.');
    }
    final length = await file.length();
    if (length == null) {
      throw const FileSystemException('Could not read the selected file size.');
    }
    if (length > ProjectExportCodec.maxImportBytes) {
      throw const FormatException('Project files must be 5 MB or smaller.');
    }
    return file.readAsBytes();
  }
}

class PlatformProjectShareSheet implements ProjectShareSheet {
  const PlatformProjectShareSheet();

  @override
  Future<ProjectShareStatus> shareJsonFile({
    required String path,
    required String title,
  }) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        title: title,
        files: [XFile(path, mimeType: 'application/json')],
      ),
    );
    return switch (result.status) {
      ShareResultStatus.success => ProjectShareStatus.shared,
      ShareResultStatus.dismissed => ProjectShareStatus.dismissed,
      ShareResultStatus.unavailable => ProjectShareStatus.unavailable,
    };
  }
}

class ProjectFileService {
  ProjectFileService({
    required this.projectRepository,
    required this.codeSnippetRepository,
    required this.codec,
    this.filePicker = const PlatformProjectJsonFilePicker(),
    this.shareSheet = const PlatformProjectShareSheet(),
    this.uuid = const Uuid(),
    this.temporaryDirectoryProvider = getTemporaryDirectory,
  });

  final ProjectRepository projectRepository;
  final CodeSnippetRepository codeSnippetRepository;
  final ProjectExportCodec codec;
  final ProjectJsonFilePicker filePicker;
  final ProjectShareSheet shareSheet;
  final Uuid uuid;
  final TemporaryDirectoryProvider temporaryDirectoryProvider;

  Future<ProjectShareStatus> exportProject(
    String projectId, {
    required bool includeCredentials,
  }) async {
    final project = await projectRepository.findById(projectId);
    if (project == null) {
      throw StateError('Project "$projectId" does not exist.');
    }
    final snippets = await codeSnippetRepository
        .watchByProject(projectId)
        .first;
    final bundle = ProjectExportBundle(
      schemaVersion: ProjectExportCodec.currentSchemaVersion,
      project: project,
      codeSnippets: snippets,
    );
    final content = codec.encode(
      bundle,
      includeCredentials: includeCredentials,
    );
    final directory = await temporaryDirectoryProvider();
    final slug = project.name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final name = slug.isEmpty ? 'project' : slug;
    final file = File(
      '${directory.path}${Platform.pathSeparator}'
      '$name-${DateTime.now().millisecondsSinceEpoch}-${uuid.v4()}.json',
    );
    await file.writeAsString(content, encoding: utf8, flush: true);
    return shareSheet.shareJsonFile(
      path: file.path,
      title: 'Export ${project.name}',
    );
  }

  Future<Result<Project?>> importProject() async {
    final Uint8List? bytes;
    try {
      bytes = await filePicker.pickJsonFile();
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not open the project file picker.',
        error: error,
        stackTrace: stackTrace,
      );
      return _failure(
        'Could not open the file picker. Please try again.',
        cause: error,
        stackTrace: stackTrace,
      );
    } on FileSystemException catch (error, stackTrace) {
      return _failure(error.message, cause: error, stackTrace: stackTrace);
    } on FormatException catch (error, stackTrace) {
      return _failure(
        error.message,
        cause: error,
        stackTrace: stackTrace,
        kind: FailureKind.validation,
      );
    }

    if (bytes == null) {
      return const Success(null);
    }
    if (bytes.length > ProjectExportCodec.maxImportBytes) {
      return _failure(
        'Project files must be 5 MB or smaller.',
        kind: FailureKind.validation,
      );
    }

    final String source;
    try {
      source = utf8.decode(bytes);
    } on FormatException catch (error, stackTrace) {
      return _failure(
        'The selected file is not valid UTF-8 JSON.',
        cause: error,
        stackTrace: stackTrace,
        kind: FailureKind.validation,
      );
    }

    final decoded = codec.decode(source);
    switch (decoded) {
      case FailureResult<ProjectExportBundle>(:final failure):
        return FailureResult(failure);
      case Success<ProjectExportBundle>(:final value):
        final projectId = uuid.v4();
        final now = DateTime.now();
        final project = value.project.copyWith(
          id: projectId,
          createdAt: now,
          updatedAt: now,
        );
        final snippets = value.codeSnippets
            .map(
              (snippet) =>
                  snippet.copyWith(id: uuid.v4(), projectId: projectId),
            )
            .toList(growable: false);
        await projectRepository.importBundle(project, snippets);
        return Success(project);
    }
  }

  FailureResult<Project?> _failure(
    String message, {
    Object? cause,
    StackTrace? stackTrace,
    FailureKind kind = FailureKind.storage,
  }) {
    return FailureResult(
      Failure(
        message: message,
        kind: kind,
        cause: cause,
        stackTrace: stackTrace,
      ),
    );
  }
}
