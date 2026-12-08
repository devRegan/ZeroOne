import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/models/board_type.dart';
import '../domain/models/dashboard_layout.dart';
import '../domain/models/project.dart';
import '../domain/templates/project_template.dart';
import '../providers/project_providers.dart';
import '../../protocol/domain/protocol_settings.dart';

class ProjectFormScreen extends ConsumerStatefulWidget {
  const ProjectFormScreen({this.projectId, super.key});

  final String? projectId;

  @override
  ConsumerState<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends ConsumerState<ProjectFormScreen> {
  static const _projectIcons = <String, IconData>{
    'memory': Icons.memory,
    'developer_board': Icons.developer_board_outlined,
    'directions_car': Icons.directions_car_outlined,
    'sensors': Icons.sensors_outlined,
  };

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  final _lineNameController = TextEditingController(text: 'value');
  final _lineUnitController = TextEditingController();

  BoardType _boardType = BoardType.other;
  String _icon = 'memory';
  ProtocolParserType _parserType = ProtocolParserType.line;
  ProjectTemplate? _selectedTemplate;
  Project? _existingProject;
  bool _isLoading = false;
  bool _isSaving = false;
  Object? _loadError;

  bool get _isEditing => widget.projectId != null;

  @override
  void initState() {
    super.initState();
    final projectId = widget.projectId;
    if (projectId != null) {
      _isLoading = true;
      unawaited(_loadProject(projectId));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _lineNameController.dispose();
    _lineUnitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MakerHubScaffold(
      title: _isEditing ? 'Edit project' : 'New project',
      selectedIndex: 0,
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: LoadingState(message: 'Loading project...'));
    }
    if (_loadError != null) {
      return Center(
        child: ErrorState(
          title: 'Could not load project',
          message: 'Please return to Projects and try again.',
          action: TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Back to Projects'),
          ),
        ),
      );
    }
    if (_isEditing && _existingProject == null) {
      return Center(
        child: ErrorState(
          title: 'Project not found',
          message: 'It may have been deleted from another screen.',
          action: TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Back to Projects'),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        AppCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Project name',
                    hintText: 'e.g. Workshop temperature monitor',
                    prefixIcon: Icon(Icons.drive_file_rename_outline),
                  ),
                  validator: (value) {
                    final name = value?.trim() ?? '';
                    if (name.isEmpty) {
                      return 'Enter a project name.';
                    }
                    if (name.length > 100) {
                      return 'Use 100 characters or fewer.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<BoardType>(
                  initialValue: _boardType,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Board type',
                    prefixIcon: Icon(Icons.memory_outlined),
                  ),
                  items: BoardType.values
                      .map(
                        (board) => DropdownMenuItem(
                          value: board,
                          child: Text(board.label),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: _isSaving
                      ? null
                      : (board) {
                          if (board != null) {
                            setState(() => _boardType = board);
                          }
                        },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _icon,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Project icon',
                    prefixIcon: Icon(_projectIcons[_icon] ?? Icons.memory),
                  ),
                  items: _projectIcons.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(
                            _iconLabel(entry.key),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: _isSaving
                      ? null
                      : (icon) {
                          if (icon != null) {
                            setState(() => _icon = icon);
                          }
                        },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 240,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'What does this project do?',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                if (!_isEditing) ...[
                  DropdownButtonFormField<ProjectTemplate?>(
                    key: const Key('project-template-picker'),
                    initialValue: _selectedTemplate,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Start from a template',
                      prefixIcon: Icon(Icons.dashboard_customize),
                    ),
                    items: [
                      const DropdownMenuItem<ProjectTemplate?>(
                        value: null,
                        child: Text('Blank project'),
                      ),
                      for (final template in ProjectTemplate.values)
                        DropdownMenuItem<ProjectTemplate?>(
                          value: template,
                          child: Text(template.title),
                        ),
                    ],
                    onChanged: _isSaving
                        ? null
                        : (template) {
                            if (template != null) {
                              _applyTemplate(template);
                            } else if (_selectedTemplate != null) {
                              _clearTemplate();
                            }
                          },
                  ),
                  if (_selectedTemplate case final template?) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${template.description}\n\nWiring: ${template.wiringNote}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _notesController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Add build notes or reminders',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Incoming sensor data',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ProtocolParserType>(
                  initialValue: _parserType,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Data format',
                    prefixIcon: Icon(Icons.data_array),
                  ),
                  items: [
                    for (final type in ProtocolParserType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(_parserLabel(type)),
                      ),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (type) {
                          if (type != null) {
                            setState(() => _parserType = type);
                          }
                        },
                ),
                if (_parserType == ProtocolParserType.line) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _lineNameController,
                    decoration: const InputDecoration(
                      labelText: 'Numeric value name',
                      hintText: 'distance_cm',
                    ),
                    validator: (value) =>
                        _parserType == ProtocolParserType.line &&
                            (value?.trim().isEmpty ?? true)
                        ? 'Enter a name for the incoming value.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _lineUnitController,
                    decoration: const InputDecoration(
                      labelText: 'Numeric value unit',
                      hintText: 'cm',
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Choose the format sent by your board. A numeric line such as '
                  '42.5 is the simplest setup for a distance sensor.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: _isSaving
                      ? 'Saving...'
                      : _isEditing
                      ? 'Save changes'
                      : 'Create project',
                  icon: _isSaving
                      ? Icons.hourglass_top
                      : _isEditing
                      ? Icons.save_outlined
                      : Icons.add,
                  expanded: true,
                  onPressed: _isSaving ? null : _saveProject,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isSaving
                      ? null
                      : () => context.go(AppRoutes.home),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _loadProject(String projectId) async {
    try {
      final project = await ref
          .read(projectRepositoryProvider)
          .findById(projectId);
      if (!mounted) {
        return;
      }
      setState(() {
        _existingProject = project;
        _isLoading = false;
        if (project != null) {
          _nameController.text = project.name;
          _descriptionController.text = project.description;
          _notesController.text = project.notes;
          _boardType = project.boardType;
          _parserType = project.protocolSettings.parserType;
          _lineNameController.text = project.protocolSettings.lineName;
          _lineUnitController.text = project.protocolSettings.lineUnit;
          _icon = _projectIcons.containsKey(project.icon)
              ? project.icon
              : 'memory';
        }
      });
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not load project for editing.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() {
          _loadError = error;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    final now = DateTime.now();
    final existing = _existingProject;
    final project = existing == null
        ? Project(
            id: const Uuid().v4(),
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            createdAt: now,
            updatedAt: now,
            boardType: _selectedTemplate?.board ?? _boardType,
            icon: _selectedTemplate?.icon ?? _icon,
            dashboardLayout:
                _selectedTemplate?.dashboardLayout ?? const DashboardLayout(),
            notes: _notesController.text.trim(),
            protocolSettings: _protocolSettings(existing?.protocolSettings),
            sensorBindings:
                _selectedTemplate?.sensorBindings ?? const <String>[],
            sensorBindingsConfigured: _selectedTemplate != null,
          )
        : existing.copyWith(
            name: _nameController.text.trim(),
            description: _descriptionController.text.trim(),
            icon: _icon,
            updatedAt: now,
            boardType: _boardType,
            notes: _notesController.text.trim(),
            protocolSettings: _protocolSettings(existing.protocolSettings),
          );

    try {
      final repository = ref.read(projectRepositoryProvider);
      if (existing == null) {
        final template = _selectedTemplate;
        if (template == null) {
          await repository.create(project);
        } else {
          await repository.importBundle(project, [
            template.createCodeSnippet(project.id),
          ]);
        }
      } else {
        await repository.update(project);
      }
      if (mounted) {
        context.go(AppRoutes.projectDashboard(project.id));
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save project.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save project: $error')),
        );
      }
    }
  }

  String _iconLabel(String icon) {
    return switch (icon) {
      'developer_board' => 'Development board',
      'directions_car' => 'Vehicle',
      'sensors' => 'Sensors',
      _ => 'Memory',
    };
  }

  void _applyTemplate(ProjectTemplate template) {
    setState(() {
      _selectedTemplate = template;
      _nameController.text = template.title;
      _descriptionController.text = template.description;
      _notesController.text = template.projectNotes;
      _boardType = template.board;
      _icon = template.icon;
      _parserType = template.protocolSettings.parserType;
      _lineNameController.text = template.protocolSettings.lineName;
      _lineUnitController.text = template.protocolSettings.lineUnit;
    });
  }

  void _clearTemplate() {
    setState(() {
      _selectedTemplate = null;
      _nameController.clear();
      _descriptionController.clear();
      _notesController.clear();
      _boardType = BoardType.other;
      _icon = 'memory';
      _parserType = ProtocolParserType.line;
      _lineNameController.text = 'value';
      _lineUnitController.clear();
    });
  }

  ProtocolSettings _protocolSettings(ProtocolSettings? existing) {
    final templateSettings = _selectedTemplate?.protocolSettings;
    final base = existing ?? templateSettings;
    return ProtocolSettings(
      parserType: _parserType,
      lineName: _lineNameController.text.trim(),
      lineUnit: _lineUnitController.text.trim(),
      keyValueSeparator: base?.keyValueSeparator ?? ':',
      keyValueUnits: base?.keyValueUnits ?? const {},
      csvHeaders: base?.csvHeaders ?? const [],
      csvUnits: base?.csvUnits ?? const [],
      jsonUnits: base?.jsonUnits ?? const {},
      binary: base?.binary ?? const BinaryPacketSettings(),
    );
  }

  String _parserLabel(ProtocolParserType type) => switch (type) {
    ProtocolParserType.line => 'One numeric value per line',
    ProtocolParserType.keyValue => 'Key/value lines',
    ProtocolParserType.csv => 'CSV rows',
    ProtocolParserType.jsonLines => 'JSON lines',
    ProtocolParserType.binary => 'Fixed binary packets',
  };
}
