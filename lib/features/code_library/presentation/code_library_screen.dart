import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../projects/domain/models/board_type.dart';
import '../../projects/domain/models/code_snippet.dart';
import '../../projects/domain/models/project.dart';
import '../../projects/domain/services/dashboard_sketch_generator.dart';
import '../../projects/providers/project_providers.dart';
import 'code_snippet_editor_dialog.dart';

class CodeLibraryScreen extends ConsumerStatefulWidget {
  const CodeLibraryScreen({
    this.projectId,
    this.generateOnOpen = false,
    this.incomingShare,
    super.key,
  });

  final String? projectId;
  final bool generateOnOpen;
  final List<SharedMediaFile>? incomingShare;

  @override
  ConsumerState<CodeLibraryScreen> createState() => _CodeLibraryScreenState();
}

class _CodeLibraryScreenState extends ConsumerState<CodeLibraryScreen> {
  static const _maxSketchBytes = 2 * 1024 * 1024;
  static const _supportedExtensions = {'ino', 'cpp', 'h'};

  final _uuid = const Uuid();
  bool _generationOpened = false;

  @override
  void initState() {
    super.initState();
    _handleIncomingShare(widget.incomingShare);
  }

  @override
  void didUpdateWidget(covariant CodeLibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.incomingShare, widget.incomingShare)) {
      _handleIncomingShare(widget.incomingShare);
    }
  }

  void _handleIncomingShare(List<SharedMediaFile>? media) {
    if (media == null || media.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_importSharedMedia(media));
    });
  }

  @override
  Widget build(BuildContext context) {
    final snippets = ref.watch(codeSnippetsProvider);
    final projects = ref.watch(codeLibraryProjectsProvider);
    if (widget.generateOnOpen && !_generationOpened && projects.hasValue) {
      _generationOpened = true;
      final values = _projectsOrEmpty(projects);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_showGenerateDialog(values));
      });
    }

    return MakerHubScaffold(
      title: 'Code Library',
      selectedIndex: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const Key('code-generate-sketch'),
                  onPressed: projects.hasValue
                      ? () => _showGenerateDialog(_projectsOrEmpty(projects))
                      : null,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Generate from dashboard'),
                ),
                OutlinedButton.icon(
                  key: const Key('code-import-file'),
                  onPressed: _importFile,
                  icon: const Icon(Icons.file_open),
                  label: const Text('Import file'),
                ),
                OutlinedButton.icon(
                  key: const Key('code-paste-sketch'),
                  onPressed: _pasteSketch,
                  icon: const Icon(Icons.content_paste),
                  label: const Text('Paste code'),
                ),
                OutlinedButton.icon(
                  key: const Key('code-new-sketch'),
                  onPressed: () => _editSketch(
                    CodeSnippet(
                      id: _uuid.v4(),
                      title: 'New sketch',
                      language: 'Arduino C++',
                      fileName: 'sketch.ino',
                      content: _starterContent,
                      board: _projectForId(
                        _projectsOrEmpty(projects),
                        widget.projectId,
                      )?.boardType,
                      projectId: widget.projectId,
                    ),
                    _projectsOrEmpty(projects),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('New sketch'),
                ),
              ],
            ),
          ),
          Expanded(
            child: snippets.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Could not load saved sketches: $error')),
              data: (items) => items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No saved sketches yet. Generate one from a project '
                          'dashboard, import a file, or paste code.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      children: [
                        for (final snippet in items)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.code),
                              title: Text(snippet.title),
                              subtitle: Text(_subtitle(snippet)),
                              trailing: PopupMenuButton<_SnippetAction>(
                                tooltip: 'Sketch actions',
                                onSelected: (action) =>
                                    _handleAction(action, snippet, projects),
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: _SnippetAction.edit,
                                    child: Text('Edit sketch'),
                                  ),
                                  PopupMenuItem(
                                    value: _SnippetAction.copy,
                                    child: Text('Copy code'),
                                  ),
                                  PopupMenuItem(
                                    value: _SnippetAction.share,
                                    child: Text('Share sketch'),
                                  ),
                                  PopupMenuItem(
                                    value: _SnippetAction.export,
                                    child: Text('Export file'),
                                  ),
                                  PopupMenuItem(
                                    value: _SnippetAction.delete,
                                    child: Text('Delete sketch'),
                                  ),
                                ],
                              ),
                              onTap: () => _editSketch(
                                snippet,
                                _projectsOrEmpty(projects),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(
    _SnippetAction action,
    CodeSnippet snippet,
    AsyncValue<List<Project>> projects,
  ) async {
    switch (action) {
      case _SnippetAction.edit:
        await _editSketch(snippet, _projectsOrEmpty(projects));
      case _SnippetAction.copy:
        await _copySketch(snippet);
      case _SnippetAction.share:
        await _shareSketch(snippet);
      case _SnippetAction.export:
        await _exportSketch(snippet);
      case _SnippetAction.delete:
        await _deleteSketch(snippet);
    }
  }

  Future<void> _showGenerateDialog(List<Project> projects) async {
    if (projects.isEmpty) {
      _showMessage('Create a project before generating a sketch.');
      return;
    }
    final selection = await showDialog<_GenerateSelection>(
      context: context,
      builder: (context) => _GenerateSketchDialog(
        projects: projects,
        projectId: widget.projectId,
      ),
    );
    if (selection == null || !mounted) return;
    final snippet = const DashboardSketchGenerator().generate(
      project: selection.project,
      transport: selection.transport,
    );
    await _editSketch(snippet, projects);
  }

  Future<void> _editSketch(CodeSnippet snippet, List<Project> projects) async {
    final edited = await showDialog<CodeSnippet>(
      context: context,
      builder: (context) =>
          CodeSnippetEditorDialog(snippet: snippet, projects: projects),
    );
    if (edited == null || !mounted) return;

    try {
      final repository = ref.read(codeSnippetRepositoryProvider);
      if (await repository.findById(edited.id) == null) {
        await repository.create(edited);
      } else {
        await repository.update(edited);
      }
      _refreshSnippets(edited.projectId);
      _showMessage('Sketch saved.');
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save sketch "${edited.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not save sketch: $error');
    }
  }

  Future<void> _importFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: _supportedExtensions.toList(),
      );
      if (result.isEmpty) return;
      final file = result.single;
      final extension = file.extension?.toLowerCase();
      if (extension == null || !_supportedExtensions.contains(extension)) {
        _showMessage('Choose an .ino, .cpp, or .h source file.');
        return;
      }
      final length = await file.length();
      if (length == null || length > _maxSketchBytes) {
        _showMessage('Sketch files must be 2 MB or smaller.');
        return;
      }
      final bytes = await file.readAsBytes();
      final content = utf8.decode(bytes);
      final fileName = _basename(file.name);
      await _editSketch(
        _newSnippet(
          content: content,
          fileName: fileName,
          title: _withoutExtension(fileName),
        ),
        _projectsOrEmpty(ref.read(codeLibraryProjectsProvider)),
      );
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not open the sketch file picker.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not open the file picker: $error');
    } on FileSystemException catch (error, stackTrace) {
      appLogger.e(
        'Could not read the selected sketch.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not read the selected file: ${error.message}');
    } on FormatException catch (error, stackTrace) {
      appLogger.e(
        'The selected sketch is not valid UTF-8.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('The sketch file is not valid UTF-8.');
    }
  }

  Future<void> _pasteSketch() async {
    final content = await showDialog<String>(
      context: context,
      builder: (context) => const _PasteSketchDialog(),
    );
    if (content == null || !mounted) return;
    await _editSketch(
      _newSnippet(
        content: content,
        fileName: 'pasted_sketch.ino',
        title: 'Pasted sketch',
      ),
      _projectsOrEmpty(ref.read(codeLibraryProjectsProvider)),
    );
  }

  Future<void> _importSharedMedia(List<SharedMediaFile> media) async {
    if (media.isEmpty || !mounted) return;
    final item = media.first;
    try {
      final String content;
      final String fileName;
      if (item.type == SharedMediaType.text) {
        content = item.path;
        fileName = 'shared_sketch.ino';
      } else if (item.type == SharedMediaType.file) {
        fileName = _basename(item.path);
        final extension = _extension(fileName);
        if (!_supportedExtensions.contains(extension)) {
          _showMessage('Shared files must be .ino, .cpp, or .h source files.');
          return;
        }
        final file = File(item.path);
        if (await file.length() > _maxSketchBytes) {
          _showMessage('Sketch files must be 2 MB or smaller.');
          return;
        }
        content = await file.readAsString(encoding: utf8);
      } else {
        _showMessage('Share source code or an .ino, .cpp, or .h file.');
        return;
      }
      if (content.trim().isEmpty) {
        _showMessage('The shared sketch is empty.');
        return;
      }
      if (utf8.encode(content).length > _maxSketchBytes) {
        _showMessage('Sketch files must be 2 MB or smaller.');
        return;
      }
      await _editSketch(
        _newSnippet(
          content: content,
          fileName: fileName,
          title: _withoutExtension(fileName),
        ),
        _projectsOrEmpty(ref.read(codeLibraryProjectsProvider)),
      );
    } on FileSystemException catch (error, stackTrace) {
      appLogger.e(
        'Could not read the shared sketch file.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not read the shared file: ${error.message}');
    } on FormatException catch (error, stackTrace) {
      appLogger.e(
        'The shared sketch is not valid UTF-8.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('The shared sketch is not valid UTF-8.');
    }
  }

  CodeSnippet _newSnippet({
    required String content,
    required String fileName,
    required String title,
  }) {
    final projects = _projectsOrEmpty(ref.read(codeLibraryProjectsProvider));
    final project = _projectForId(projects, widget.projectId);
    return CodeSnippet(
      id: _uuid.v4(),
      title: title.isEmpty ? 'Imported sketch' : title,
      language: 'Arduino C++',
      fileName: fileName,
      content: content,
      board: project?.boardType,
      projectId: project?.id,
    );
  }

  Future<void> _copySketch(CodeSnippet snippet) async {
    try {
      await Clipboard.setData(ClipboardData(text: snippet.content));
      _showMessage('Sketch copied to clipboard.');
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not copy sketch "${snippet.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not copy sketch: $error');
    }
  }

  Future<void> _exportSketch(CodeSnippet snippet) async {
    try {
      final destination = await FilePicker.saveFile(
        fileName: _fileNameFor(snippet),
        bytes: Uint8List.fromList(utf8.encode(snippet.content)),
        mimeType: 'text/x-c++src',
        dialogTitle: 'Export Arduino sketch',
      );
      if (destination != null && mounted) {
        _showMessage('Sketch exported to $destination');
      }
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not export sketch "${snippet.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not export sketch: $error');
    }
  }

  Future<void> _shareSketch(CodeSnippet snippet) async {
    try {
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}${Platform.pathSeparator}'
          '${_uuid.v4()}-${_fileNameFor(snippet)}';
      final file = File(path);
      await file.writeAsString(snippet.content, encoding: utf8, flush: true);
      final result = await SharePlus.instance.share(
        ShareParams(
          title: snippet.title,
          files: [XFile(file.path, mimeType: 'text/x-c++src')],
        ),
      );
      if (!mounted) return;
      _showMessage(
        switch (result.status) {
          ShareResultStatus.success => 'Sketch shared.',
          ShareResultStatus.dismissed => 'Share cancelled.',
          ShareResultStatus.unavailable =>
            'No app is available to share this sketch.',
        },
      );
    } on FileSystemException catch (error, stackTrace) {
      appLogger.e(
        'Could not prepare sketch "${snippet.id}" for sharing.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not prepare sketch for sharing: ${error.message}');
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not share sketch "${snippet.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not share sketch: $error');
    }
  }

  Future<void> _deleteSketch(CodeSnippet snippet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete sketch?'),
        content: Text('Delete "${snippet.title}" from the Code Library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(codeSnippetRepositoryProvider).delete(snippet.id);
      _refreshSnippets(snippet.projectId);
      _showMessage('Sketch deleted.');
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not delete sketch "${snippet.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not delete sketch: $error');
    }
  }

  void _refreshSnippets(String? projectId) {
    ref.invalidate(codeSnippetsProvider);
    if (projectId != null) {
      ref.invalidate(projectCodeSnippetsProvider(projectId));
    }
  }

  String _subtitle(CodeSnippet snippet) {
    final details = <String>[
      snippet.board?.label ?? 'Any board',
      snippet.fileName.isEmpty ? snippet.language : snippet.fileName,
      if (snippet.projectId != null) 'Project linked',
      if (snippet.tags.isNotEmpty) snippet.tags.join(', '),
    ];
    return details.join(' • ');
  }

  String _fileNameFor(CodeSnippet snippet) {
    final supplied = _basename(snippet.fileName.trim());
    final extension = _extension(supplied);
    if (_supportedExtensions.contains(extension)) return supplied;
    final base = _slug(_withoutExtension(snippet.title));
    return '${base.isEmpty ? 'sketch' : base}.ino';
  }

  String _basename(String value) =>
      value.replaceAll('\\', '/').split('/').last.trim();

  String _withoutExtension(String value) {
    final dot = value.lastIndexOf('.');
    return dot <= 0 ? value : value.substring(0, dot);
  }

  String _extension(String value) {
    final dot = value.lastIndexOf('.');
    return dot < 0 ? '' : value.substring(dot + 1).toLowerCase();
  }

  String _slug(String value) => value
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _GenerateSketchDialog extends StatefulWidget {
  const _GenerateSketchDialog({required this.projects, this.projectId});

  final List<Project> projects;
  final String? projectId;

  @override
  State<_GenerateSketchDialog> createState() => _GenerateSketchDialogState();
}

class _GenerateSketchDialogState extends State<_GenerateSketchDialog> {
  late Project _project =
      _projectForId(widget.projects, widget.projectId) ?? widget.projects.first;
  SketchTransport _transport = SketchTransport.usbSerial;

  @override
  Widget build(BuildContext context) {
    final transports = SketchTransport.values.where(
      (transport) =>
          transport != SketchTransport.bluetoothSerial ||
          _project.boardType == BoardType.esp32,
    );
    if (!transports.contains(_transport)) {
      _transport = SketchTransport.usbSerial;
    }
    return AlertDialog(
      title: const Text('Generate dashboard sketch'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<Project>(
            initialValue: _project,
            decoration: const InputDecoration(labelText: 'Project'),
            items: [
              for (final project in widget.projects)
                DropdownMenuItem(value: project, child: Text(project.name)),
            ],
            onChanged: (project) {
              if (project != null) setState(() => _project = project);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<SketchTransport>(
            initialValue: _transport,
            decoration: const InputDecoration(labelText: 'Transport'),
            items: [
              for (final transport in transports)
                DropdownMenuItem(
                  value: transport,
                  child: Text(transport.label),
                ),
            ],
            onChanged: (transport) {
              if (transport != null) setState(() => _transport = transport);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('code-generate-confirm'),
          onPressed: () => Navigator.pop(
            context,
            _GenerateSelection(project: _project, transport: _transport),
          ),
          child: const Text('Generate'),
        ),
      ],
    );
  }
}

class _PasteSketchDialog extends StatefulWidget {
  const _PasteSketchDialog();

  @override
  State<_PasteSketchDialog> createState() => _PasteSketchDialogState();
}

class _PasteSketchDialogState extends State<_PasteSketchDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Paste sketch'),
    content: SizedBox(
      width: 720,
      child: TextField(
        controller: _controller,
        minLines: 10,
        maxLines: 16,
        decoration: const InputDecoration(
          labelText: 'Arduino / ESP source code',
          border: OutlineInputBorder(),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final content = _controller.text;
          if (content.trim().isNotEmpty) Navigator.pop(context, content);
        },
        child: const Text('Continue'),
      ),
    ],
  );
}

Project? _projectForId(List<Project> projects, String? projectId) {
  if (projectId == null) return null;
  for (final project in projects) {
    if (project.id == projectId) return project;
  }
  return null;
}

List<Project> _projectsOrEmpty(AsyncValue<List<Project>> value) =>
    switch (value) {
      AsyncData<List<Project>>(:final value) => value,
      _ => const <Project>[],
    };

const _starterContent = '''#include <Arduino.h>

void setup() {
  Serial.begin(115200);
}

void loop() {
  // Add your sketch here.
}
''';

enum _SnippetAction { edit, copy, share, export, delete }

class _GenerateSelection {
  const _GenerateSelection({required this.project, required this.transport});

  final Project project;
  final SketchTransport transport;
}
