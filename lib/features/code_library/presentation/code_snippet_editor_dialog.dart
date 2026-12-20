import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../projects/domain/models/board_type.dart';
import '../../projects/domain/models/code_snippet.dart';
import '../../projects/domain/models/project.dart';
import 'cpp_syntax_text_controller.dart';

class CodeSnippetEditorDialog extends StatefulWidget {
  const CodeSnippetEditorDialog({
    required this.snippet,
    required this.projects,
    super.key,
  });

  final CodeSnippet snippet;
  final List<Project> projects;

  @override
  State<CodeSnippetEditorDialog> createState() =>
      _CodeSnippetEditorDialogState();
}

class _CodeSnippetEditorDialogState extends State<CodeSnippetEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.snippet.title,
  );
  late final _fileNameController = TextEditingController(
    text: widget.snippet.fileName.isEmpty
        ? _suggestedFileName(widget.snippet.title)
        : widget.snippet.fileName,
  );
  late final _tagsController = TextEditingController(
    text: widget.snippet.tags.join(', '),
  );
  late final _notesController = TextEditingController(
    text: widget.snippet.notes,
  );
  late final _wiringController = TextEditingController(
    text: widget.snippet.wiringNotes,
  );
  late final _librariesController = TextEditingController(
    text: widget.snippet.libraries.join(', '),
  );
  late final _codeController = CppSyntaxTextController(
    text: widget.snippet.content,
  );
  late BoardType? _board = widget.snippet.board;
  late String? _projectId = widget.snippet.projectId;

  @override
  void dispose() {
    _titleController.dispose();
    _fileNameController.dispose();
    _tagsController.dispose();
    _notesController.dispose();
    _wiringController.dispose();
    _librariesController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Arduino sketch'),
    content: SizedBox(
      width: 900,
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                TextFormField(
                  key: const Key('sketch-title'),
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: _requiredValue,
                ),
                TextFormField(
                  key: const Key('sketch-file-name'),
                  controller: _fileNameController,
                  decoration: const InputDecoration(
                    labelText: 'File name (.ino, .cpp, or .h)',
                  ),
                  validator: _validateFileName,
                ),
                DropdownButtonFormField<BoardType?>(
                  key: const Key('sketch-board'),
                  initialValue: _board,
                  decoration: const InputDecoration(labelText: 'Board'),
                  items: [
                    const DropdownMenuItem<BoardType?>(
                      value: null,
                      child: Text('Any board'),
                    ),
                    for (final board in BoardType.values)
                      DropdownMenuItem<BoardType?>(
                        value: board,
                        child: Text(board.label),
                      ),
                  ],
                  onChanged: (board) => setState(() => _board = board),
                ),
                DropdownButtonFormField<String?>(
                  key: const Key('sketch-project'),
                  initialValue: _projectId,
                  decoration: const InputDecoration(
                    labelText: 'Linked project',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Not linked'),
                    ),
                    for (final project in widget.projects)
                      DropdownMenuItem<String?>(
                        value: project.id,
                        child: Text(project.name),
                      ),
                  ],
                  onChanged: (projectId) =>
                      setState(() => _projectId = projectId),
                ),
                TextFormField(
                  key: const Key('sketch-tags'),
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Tags',
                    helperText: 'Separate tags with commas.',
                  ),
                ),
                TextFormField(
                  key: const Key('sketch-notes'),
                  controller: _notesController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                TextFormField(
                  key: const Key('sketch-wiring-notes'),
                  controller: _wiringController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Wiring notes'),
                ),
                TextFormField(
                  key: const Key('sketch-libraries'),
                  controller: _librariesController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Libraries',
                    helperText: 'Separate library names with commas.',
                  ),
                ),
                Text(
                  'Arduino / ESP source',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).dividerColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: TextField(
                    key: const Key('sketch-source-editor'),
                    controller: _codeController,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    autocorrect: false,
                    enableSuggestions: false,
                    keyboardType: TextInputType.multiline,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      height: 1.35,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Paste or edit your C++ sketch',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('sketch-save'),
        onPressed: _save,
        child: const Text('Save sketch'),
      ),
    ],
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final fileName = _fileNameController.text.trim();
    if (utf8.encode(_codeController.text).length > 2 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sketch files must be 2 MB or smaller.')),
      );
      return;
    }
    Navigator.pop(
      context,
      widget.snippet.copyWith(
        title: title,
        language: 'Arduino C++',
        fileName: fileName,
        content: _codeController.text,
        board: _board,
        tags: _splitList(_tagsController.text),
        notes: _notesController.text.trim(),
        wiringNotes: _wiringController.text.trim(),
        libraries: _splitList(_librariesController.text),
        projectId: _projectId,
      ),
    );
  }

  String? _requiredValue(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  String? _validateFileName(String? value) {
    final required = _requiredValue(value);
    if (required != null) return required;
    final extension = value!.split('.').last.toLowerCase();
    if (!const {'ino', 'cpp', 'h'}.contains(extension)) {
      return 'Use an .ino, .cpp, or .h extension.';
    }
    if (value.contains('/') || value.contains('\\')) {
      return 'Enter a file name, not a path.';
    }
    return null;
  }

  List<String> _splitList(String value) => value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toSet()
      .toList(growable: false);

  String _suggestedFileName(String title) {
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return '${slug.isEmpty ? 'sketch' : slug}.ino';
  }
}
