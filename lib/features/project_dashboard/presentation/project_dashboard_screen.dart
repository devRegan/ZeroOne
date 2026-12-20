import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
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
import '../../../core/widgets/section_header.dart';
import '../../../app/providers/app_settings_provider.dart';
import '../../connections/domain/device_connection.dart' as connection;
import '../../connections/domain/connection_status.dart';
import '../../connections/providers/connection_providers.dart';
import '../../projects/domain/models/board_type.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/domain/models/dashboard_layout.dart';
import '../../projects/domain/models/project.dart';
import '../../projects/providers/project_providers.dart';
import '../../protocol/data/command_builder.dart';
import '../../protocol/domain/parsed_data.dart';
import '../../protocol/domain/protocol_settings.dart';
import 'dashboard_widget_renderer.dart';
import 'dashboard_widget_settings_sheet.dart';

enum _WidgetEditAction { settings, duplicate, delete }

class ProjectDashboardScreen extends ConsumerStatefulWidget {
  const ProjectDashboardScreen({required this.projectId, super.key});

  final String projectId;

  @override
  ConsumerState<ProjectDashboardScreen> createState() =>
      _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState
    extends ConsumerState<ProjectDashboardScreen> {
  static const _allOrientations = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  bool _landscapeLocked = false;
  bool _editing = false;
  Project? _projectOverride;
  String? _selectedPageId;
  final List<DashboardLayout> _undoStack = [];
  final List<DashboardLayout> _redoStack = [];
  StreamSubscription<ParsedDataValue>? _parsedSubscription;
  final Map<String, ParsedDataValue> _values = {};
  final List<String> _log = [];
  bool _listening = false;

  @override
  void didUpdateWidget(covariant ProjectDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId) {
      _projectOverride = null;
      _selectedPageId = null;
      _editing = false;
      _undoStack.clear();
      _redoStack.clear();
      _values.clear();
      _log.clear();
      _listening = false;
      unawaited(_parsedSubscription?.cancel());
      _parsedSubscription = null;
    }
  }

  @override
  void dispose() {
    unawaited(_parsedSubscription?.cancel());
    if (_landscapeLocked) unawaited(_restoreOrientations());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(connectionManagerProvider, (previous, next) {
      final oldState = previous?[widget.projectId]?.state;
      final newState = next[widget.projectId]?.state;
      if (newState == connection.ConnectionState.connected &&
          oldState != newState) {
        _subscribeToParsedData();
      } else if (newState != connection.ConnectionState.connected) {
        _listening = false;
        unawaited(_parsedSubscription?.cancel());
        _parsedSubscription = null;
      }
    });

    final currentStatus = ref.watch(
      connectionManagerProvider,
    )[widget.projectId];
    if (currentStatus?.state == connection.ConnectionState.connected &&
        !_listening) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _subscribeToParsedData();
      });
    }

    final project = ref.watch(projectProvider(widget.projectId));
    return project.when(
      data: (value) {
        final project = value == null ? null : _activeProject(value);
        return MakerHubScaffold(
          title: project?.name ?? 'Project dashboard',
          selectedIndex: 0,
          floatingActionButton: project == null
              ? null
              : FloatingActionButton.extended(
                  key: const Key('dashboard-emergency-stop'),
                  heroTag: 'dashboard-emergency-stop',
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                  onPressed:
                      currentStatus?.state ==
                          connection.ConnectionState.connected
                      ? () => _emergencyStop(project.id)
                      : null,
                  icon: const Icon(Icons.emergency),
                  label: const Text('STOP'),
                ),
          child: project == null
              ? Center(
                  child: ErrorState(
                    title: 'Project not found',
                    message: 'This project may have been deleted.',
                    action: TextButton(
                      onPressed: () => context.go(AppRoutes.home),
                      child: const Text('Back to Projects'),
                    ),
                  ),
                )
              : _buildProject(project, currentStatus),
        );
      },
      loading: () => const MakerHubScaffold(
        title: 'Project dashboard',
        selectedIndex: 0,
        child: Center(child: LoadingState(message: 'Loading project...')),
      ),
      error: (error, stackTrace) => MakerHubScaffold(
        title: 'Project dashboard',
        selectedIndex: 0,
        child: Center(
          child: ErrorState(
            title: 'Could not load project',
            message: error.toString(),
            action: TextButton(
              onPressed: () =>
                  ref.invalidate(projectProvider(widget.projectId)),
              child: const Text('Try again'),
            ),
          ),
        ),
      ),
    );
  }

  Project _activeProject(Project loaded) {
    final override = _projectOverride;
    if (override == null ||
        override.id != loaded.id ||
        loaded.updatedAt.isAfter(override.updatedAt)) {
      _projectOverride = loaded;
    }
    return _projectOverride!;
  }

  Widget _buildProject(Project project, ProjectConnectionStatus? status) {
    ref
        .read(connectionManagerProvider.notifier)
        .configureStopCommands(project.id, _stopCommandsFor(project));
    final pages = _pagesFor(project.dashboardLayout);
    if (_selectedPageId == null ||
        !pages.any((page) => page.id == _selectedPageId)) {
      final storedPage = pages.where(
        (page) => page.id == project.dashboardLayout.activePageId,
      );
      _selectedPageId = storedPage.isEmpty
          ? pages.first.id
          : storedPage.first.id;
    }
    final activePage = pages.firstWhere((page) => page.id == _selectedPageId);
    final useSample =
        pages.length == 1 &&
        activePage.widgets.isEmpty &&
        project.dashboardLayout.pages.isEmpty &&
        project.dashboardLayout.widgets.isEmpty;
    final widgets = _editing
        ? activePage.widgets
        : useSample
        ? _sampleWidgets
        : activePage.widgets;
    final editingUnlocked = _editing && !project.dashboardLayout.locked;
    final isConnected = status?.state == connection.ConnectionState.connected;
    final isBusy =
        status?.state == connection.ConnectionState.connecting ||
        status?.state == connection.ConnectionState.disconnecting ||
        status?.state == connection.ConnectionState.reconnecting;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SectionHeader(
          title: project.name,
          subtitle: '${project.boardType.label} • Dashboard',
          trailing: Wrap(
            spacing: 4,
            children: [
              IconButton(
                tooltip: 'Edit project',
                onPressed: () => context.go(AppRoutes.projectEdit(project.id)),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Sensor monitor',
                onPressed: () =>
                    context.push(AppRoutes.sensorMonitor(project.id)),
                icon: const Icon(Icons.show_chart),
              ),
              IconButton(
                tooltip: 'Terminal',
                onPressed: () => context.push(AppRoutes.terminal(project.id)),
                icon: const Icon(Icons.terminal),
              ),
              IconButton(
                key: const Key('dashboard-generate-sketch'),
                tooltip: 'Generate Arduino sketch',
                onPressed: () => context.push(
                  AppRoutes.codeLibraryLocation(
                    projectId: project.id,
                    generate: true,
                  ),
                ),
                icon: const Icon(Icons.code),
              ),
              IconButton(
                key: const Key('dashboard-edit-mode'),
                tooltip: _editing ? 'Finish editing' : 'Edit dashboard',
                onPressed: project.dashboardLayout.locked && !_editing
                    ? () => _showMessage('Unlock the layout before editing.')
                    : () => setState(() => _editing = !_editing),
                icon: Icon(_editing ? Icons.check : Icons.dashboard_customize),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (project.dashboardLayout.locked)
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_outline),
              title: const Text('Dashboard layout is locked'),
              trailing: TextButton(
                key: const Key('dashboard-unlock-layout'),
                onPressed: () => _setLayoutLocked(project, false),
                child: const Text('Unlock'),
              ),
            ),
          ),
        if (project.dashboardLayout.locked) const SizedBox(height: 12),
        AppCard(
          child: SwitchListTile.adaptive(
            key: const Key('landscape-orientation-switch'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Lock dashboard to landscape'),
            subtitle: const Text(
              'Use the wider layout for controller screens.',
            ),
            value: _landscapeLocked,
            onChanged: _setLandscapeLock,
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 520;
              final stateName = status?.state.name ?? 'disconnected';
              final stateLabel =
                  '${stateName[0].toUpperCase()}${stateName.substring(1)}';
              final action = FilledButton.tonalIcon(
                key: const Key('dashboard-connection-action'),
                onPressed: isBusy
                    ? null
                    : () => isConnected
                          ? _disconnect(project.id)
                          : _connect(project),
                icon: Icon(isConnected ? Icons.link_off : Icons.link),
                label: Text(
                  isConnected ? 'Disconnect' : _connectLabel(project),
                ),
              );
              final message = status?.lastMessage;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isConnected ? Icons.check_circle : Icons.link_off,
                        color: isConnected
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          stateLabel,
                          key: const Key('dashboard-connection-state'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (!compact) action,
                    ],
                  ),
                  if (message != null && message.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (status?.state == connection.ConnectionState.error) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Connection error: ${message ?? 'Unknown error'}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  if (compact) ...[
                    const SizedBox(height: 12),
                    SizedBox(width: double.infinity, child: action),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        if (editingUnlocked) _buildEditorToolbar(project),
        if (pages.length > 1 || editingUnlocked)
          _buildPageTabs(project, pages, activePage),
        Row(
          children: [
            Expanded(
              child: SectionHeader(
                title: activePage.name,
                subtitle: useSample && !_editing
                    ? 'Sample controller'
                    : '${widgets.length} ${widgets.length == 1 ? 'widget' : 'widgets'}',
              ),
            ),
          ],
        ),
        if (useSample && !_editing)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Sample controls are ready to try with the Mock connection. '
              'Enter edit mode to customize or replace this template.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        _buildCanvas(
          project: project,
          page: activePage,
          widgets: widgets,
          editing: editingUnlocked,
        ),
        if (project.notes.trim().isNotEmpty) ...[
          const SizedBox(height: 20),
          const SectionHeader(title: 'Notes'),
          const SizedBox(height: 8),
          AppCard(child: Text(project.notes)),
        ],
      ],
    );
  }

  Widget _buildEditorToolbar(Project project) {
    final layout = project.dashboardLayout;
    return AppCard(
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          IconButton(
            key: const Key('dashboard-undo'),
            tooltip: 'Undo',
            onPressed: _undoStack.isEmpty ? null : () => _undo(project),
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            key: const Key('dashboard-redo'),
            tooltip: 'Redo',
            onPressed: _redoStack.isEmpty ? null : () => _redo(project),
            icon: const Icon(Icons.redo),
          ),
          FilledButton.tonalIcon(
            key: const Key('dashboard-add-widget'),
            onPressed: () => _showWidgetPalette(project),
            icon: const Icon(Icons.add),
            label: const Text('Add widget'),
          ),
          IconButton(
            key: const Key('dashboard-add-page'),
            tooltip: 'Add page',
            onPressed: () => _addPage(project),
            icon: const Icon(Icons.library_add),
          ),
          IconButton(
            key: const Key('dashboard-reset-template'),
            tooltip: 'Reset to template',
            onPressed: () => _resetToTemplate(project),
            icon: const Icon(Icons.restart_alt),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Lock'),
              Switch.adaptive(
                key: const Key('dashboard-layout-lock'),
                value: layout.locked,
                onChanged: (value) => _setLayoutLocked(project, value),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPageTabs(
    Project project,
    List<DashboardPage> pages,
    DashboardPage activePage,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final page in pages)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              key: Key('dashboard-page-${page.id}'),
              label: Text(page.name),
              selected: page.id == activePage.id,
              onSelected: (_) => _selectPage(project, page),
            ),
          ),
        if (_editing && !project.dashboardLayout.locked)
          IconButton(
            tooltip: 'Add page',
            onPressed: () => _addPage(project),
            icon: const Icon(Icons.add),
          ),
      ],
    ),
  );

  Widget _buildCanvas({
    required Project project,
    required DashboardPage page,
    required List<DashboardWidgetConfig> widgets,
    required bool editing,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      const columns = 6;
      const rowHeight = 220.0;
      final canvasWidth = constraints.maxWidth;
      final cellWidth = canvasWidth / columns;
      final normalized = _normalizePositions(widgets);
      final occupiedRows = normalized.fold<int>(
        editing ? 3 : 1,
        (rows, config) =>
            math.max(rows, config.y.clamp(0, 40) + config.height.clamp(1, 4)),
      );
      final canvasHeight = occupiedRows * rowHeight;
      return DragTarget<DashboardWidgetConfig>(
        key: const Key('dashboard-widget-grid'),
        onAcceptWithDetails: editing
            ? (details) {
                final renderObject = context.findRenderObject();
                if (renderObject is! RenderBox) return;
                final local = renderObject.globalToLocal(details.offset);
                final x = (local.dx / cellWidth).floor().clamp(0, columns - 1);
                final y = (local.dy / rowHeight).floor().clamp(0, 40);
                _moveWidget(project, page, details.data, x, y);
              }
            : null,
        builder: (context, candidateData, rejectedData) => SizedBox(
          width: canvasWidth,
          height: canvasHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DashboardGridPainter(
                    columns: columns,
                    rowHeight: rowHeight,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              for (final config in normalized)
                _positionedWidget(
                  project: project,
                  page: page,
                  config: config,
                  editing: editing,
                  cellWidth: cellWidth,
                  rowHeight: rowHeight,
                ),
              if (editing && widgets.isEmpty)
                const Center(
                  child: Text('Add a widget to start building this page.'),
                ),
              if (editing && candidateData.isNotEmpty)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color: Theme.of(context).colorScheme.primary
                          .withValues(alpha: 0.08),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _positionedWidget({
    required Project project,
    required DashboardPage page,
    required DashboardWidgetConfig config,
    required bool editing,
    required double cellWidth,
    required double rowHeight,
  }) {
    final x = config.x.clamp(0, 5);
    final y = config.y.clamp(0, 40);
    final width = config.width.clamp(1, 6 - x);
    final height = config.height.clamp(1, 4);
    final parsed = _values[config.dataBinding];
    final appSettings = switch (ref.watch(appSettingsProvider)) {
      AsyncData<AppSettings>(:final value) => value,
      _ => const AppSettings(),
    };
    final dragHandle = Draggable<DashboardWidgetConfig>(
      data: config,
      feedback: Material(
        color: Colors.transparent,
        child: Chip(
          avatar: const Icon(Icons.drag_indicator),
          label: Text(config.label.isEmpty ? config.type : config.label),
        ),
      ),
      childWhenDragging: const SizedBox(
        width: 40,
        height: 40,
        child: Icon(Icons.open_with),
      ),
      child: IconButton.filledTonal(
        key: Key('dashboard-drag-${config.id}'),
        tooltip: 'Drag to move',
        onPressed: () {},
        icon: const Icon(Icons.drag_indicator),
        visualDensity: VisualDensity.compact,
      ),
    );
    final editActions = PopupMenuButton<_WidgetEditAction>(
      key: Key('dashboard-widget-actions-${config.id}'),
      tooltip: 'Widget actions',
      onSelected: (action) {
        switch (action) {
          case _WidgetEditAction.settings:
            unawaited(_editWidget(project, config));
            break;
          case _WidgetEditAction.duplicate:
            unawaited(_duplicateWidget(project, page, config));
            break;
          case _WidgetEditAction.delete:
            unawaited(_deleteWidget(project, page, config));
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          key: Key('dashboard-settings-${config.id}'),
          value: _WidgetEditAction.settings,
          child: const Text('Widget settings'),
        ),
        PopupMenuItem(
          key: Key('dashboard-duplicate-${config.id}'),
          value: _WidgetEditAction.duplicate,
          child: const Text('Duplicate widget'),
        ),
        PopupMenuItem(
          key: Key('dashboard-delete-${config.id}'),
          value: _WidgetEditAction.delete,
          child: const Text('Delete widget'),
        ),
      ],
    );

    return Positioned(
      key: Key('dashboard-positioned-${config.id}'),
      left: x * cellWidth + 4,
      top: y * rowHeight + 4,
      width: width * cellWidth - 8,
      height: height * rowHeight - 8,
      child: GestureDetector(
        onLongPress: editing ? () => _editWidget(project, config) : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DashboardWidgetRenderer(
                key: ValueKey(config.id),
                config: config,
                value: parsed?.value,
                log: _log,
                onCommand: _sendCommand,
                sensorEnabled: !editing,
                hapticsEnabled: appSettings.hapticsEnabled,
                unitSystem: appSettings.unitSystem,
                editing: editing,
                editLeading: editing ? dragHandle : null,
                editActions: editing ? editActions : null,
              ),
            ),
            if (editing)
              Positioned(
                right: 2,
                bottom: 2,
                child: _ResizeHandle(
                  cellWidth: cellWidth,
                  rowHeight: rowHeight,
                  onResize: (widthDelta, heightDelta) {
                    final nextWidth = (width + widthDelta).clamp(1, 6 - x);
                    final nextHeight = (height + heightDelta).clamp(1, 4);
                    _resizeWidget(project, page, config, nextWidth, nextHeight);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<DashboardWidgetConfig> _normalizePositions(
    List<DashboardWidgetConfig> widgets,
  ) {
    final needsInitialPlacement =
        widgets.length > 1 &&
        widgets.every((widget) => widget.x == 0 && widget.y == 0);
    final normalized = <DashboardWidgetConfig>[];
    for (var index = 0; index < widgets.length; index++) {
      final config = widgets[index];
      final width = needsInitialPlacement && config.width == 1
          ? 3
          : config.width.clamp(1, 6);
      normalized.add(
        config.copyWith(
          x: needsInitialPlacement
              ? (index % 2) * 3
              : config.x.clamp(0, 6 - width),
          y: needsInitialPlacement ? index ~/ 2 : config.y.clamp(0, 40),
          width: width,
        ),
      );
    }
    return normalized;
  }

  List<DashboardPage> _pagesFor(DashboardLayout layout) {
    if (layout.pages.isNotEmpty) return layout.pages;
    return [
      DashboardPage(
        id: 'main',
        name: 'Page 1',
        widgets: _normalizePositions(layout.widgets),
      ),
    ];
  }

  DashboardLayout _withPages(
    DashboardLayout layout,
    List<DashboardPage> pages, {
    String? activePageId,
  }) => layout.copyWith(
    pages: pages,
    widgets: pages.isEmpty ? const [] : pages.first.widgets,
    activePageId: activePageId ?? layout.activePageId,
  );

  Future<void> _selectPage(Project project, DashboardPage page) async {
    setState(() => _selectedPageId = page.id);
    await _saveLayout(
      project,
      project.dashboardLayout.copyWith(activePageId: page.id),
      recordHistory: false,
    );
  }

  Future<void> _addPage(Project project) async {
    final pages = _pagesFor(project.dashboardLayout);
    final page = DashboardPage(
      id: const Uuid().v4(),
      name: 'Page ${pages.length + 1}',
    );
    final saved = await _saveLayout(
      project,
      _withPages(project.dashboardLayout, [
        ...pages,
        page,
      ], activePageId: page.id),
    );
    if (saved && mounted) setState(() => _selectedPageId = page.id);
  }

  Future<void> _showWidgetPalette(Project project) async {
    final type = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Choose a widget')),
            for (final type in _widgetTypes)
              ListTile(
                leading: Icon(_widgetIcon(type)),
                title: Text(_widgetLabel(type)),
                onTap: () => Navigator.pop(context, type),
              ),
          ],
        ),
      ),
    );
    if (type == null || !mounted) return;
    final pages = _pagesFor(project.dashboardLayout);
    final page = pages.firstWhere((item) => item.id == _selectedPageId);
    final position = _nextPosition(page.widgets.length);
    final config = _newWidget(type, position.$1, position.$2);
    await _replacePageWidgets(project, page, [...page.widgets, config]);
  }

  Future<void> _editWidget(
    Project project,
    DashboardWidgetConfig config,
  ) async {
    final updated = await showModalBottomSheet<DashboardWidgetConfig>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => DashboardWidgetSettingsSheet(
        config: config,
        value: _values[config.dataBinding]?.value,
      ),
    );
    if (updated == null || !mounted) return;
    final page = _pagesFor(project.dashboardLayout)
        .firstWhere((item) => item.id == _selectedPageId);
    await _replacePageWidgets(project, page, [
      for (final item in page.widgets)
        if (item.id == updated.id) updated else item,
    ]);
  }

  Future<void> _duplicateWidget(
    Project project,
    DashboardPage page,
    DashboardWidgetConfig config,
  ) async {
    final position = _nextPosition(page.widgets.length);
    final copy = config.copyWith(
      id: const Uuid().v4(),
      order: page.widgets.length,
      x: position.$1,
      y: position.$2,
      label: config.label.isEmpty ? '' : '${config.label} copy',
    );
    await _replacePageWidgets(project, page, [...page.widgets, copy]);
  }

  Future<void> _deleteWidget(
    Project project,
    DashboardPage page,
    DashboardWidgetConfig config,
  ) => _replacePageWidgets(
    project,
    page,
    page.widgets.where((item) => item.id != config.id).toList(),
  );

  Future<void> _moveWidget(
    Project project,
    DashboardPage page,
    DashboardWidgetConfig config,
    int x,
    int y,
  ) async {
    await _replacePageWidgets(project, page, [
      for (final item in page.widgets)
        if (item.id == config.id)
          item.copyWith(
            x: x.clamp(0, 6 - item.width.clamp(1, 6)),
            y: y.clamp(0, 40),
          )
        else
          item,
    ]);
  }

  Future<void> _resizeWidget(
    Project project,
    DashboardPage page,
    DashboardWidgetConfig config,
    int width,
    int height,
  ) async {
    if (config.width == width && config.height == height) return;
    await _replacePageWidgets(project, page, [
      for (final item in page.widgets)
        if (item.id == config.id)
          item.copyWith(width: width, height: height)
        else
          item,
    ]);
  }

  Future<void> _replacePageWidgets(
    Project project,
    DashboardPage page,
    List<DashboardWidgetConfig> widgets,
  ) {
    final pages = [
      for (final item in _pagesFor(project.dashboardLayout))
        if (item.id == page.id) item.copyWith(widgets: widgets) else item,
    ];
    return _saveLayout(project, _withPages(project.dashboardLayout, pages));
  }

  Future<void> _setLayoutLocked(Project project, bool locked) async {
    final saved = await _saveLayout(
      project,
      project.dashboardLayout.copyWith(locked: locked),
    );
    if (saved && locked && mounted) setState(() => _editing = false);
  }

  Future<void> _resetToTemplate(Project project) async {
    final page = DashboardPage(
      id: 'template-main',
      name: 'Main',
      widgets: _sampleWidgets,
    );
    final saved = await _saveLayout(
      project,
      DashboardLayout(
        pages: [page],
        widgets: page.widgets,
        activePageId: page.id,
      ),
    );
    if (saved && mounted) {
      setState(() {
        _selectedPageId = page.id;
        _editing = false;
      });
    }
  }

  Future<void> _undo(Project project) async {
    if (_undoStack.isEmpty) return;
    final target = _undoStack.removeLast();
    _redoStack.add(project.dashboardLayout);
    final saved = await _saveLayout(project, target, recordHistory: false);
    if (!saved && mounted) {
      setState(() {
        _undoStack.add(target);
        _redoStack.removeLast();
      });
    }
  }

  Future<void> _redo(Project project) async {
    if (_redoStack.isEmpty) return;
    final target = _redoStack.removeLast();
    _undoStack.add(project.dashboardLayout);
    final saved = await _saveLayout(project, target, recordHistory: false);
    if (!saved && mounted) {
      setState(() {
        _redoStack.add(target);
        _undoStack.removeLast();
      });
    }
  }

  Future<bool> _saveLayout(
    Project project,
    DashboardLayout layout, {
    bool recordHistory = true,
  }) async {
    if (recordHistory) {
      _undoStack.add(project.dashboardLayout);
      if (_undoStack.length > 50) _undoStack.removeAt(0);
      _redoStack.clear();
    }
    final updated = project.copyWith(
      dashboardLayout: layout,
      updatedAt: DateTime.now(),
    );
    try {
      await ref.read(projectRepositoryProvider).update(updated);
      if (!mounted) return true;
      setState(() => _projectOverride = updated);
      return true;
    } catch (error, stackTrace) {
      if (recordHistory && _undoStack.isNotEmpty) _undoStack.removeLast();
      appLogger.e(
        'Could not save dashboard layout for "${project.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) _showMessage('Could not save dashboard: $error');
      return false;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  (int, int) _nextPosition(int index) => ((index % 2) * 3, index ~/ 2);

  DashboardWidgetConfig _newWidget(String type, int x, int y) {
    final label = _widgetLabel(type);
    final commandTemplate = switch (type) {
      'button' => 'COMMAND {value}\n',
      'switch' => 'SWITCH {value}\n',
      'slider' => 'VALUE {value}\n',
      'joystick' => 'MOVE {x},{y}\n',
      'dpad' => 'DIRECTION {direction}\n',
      'text' => '{text}\n',
      'phoneSensor' => 'DRIVE {x},{y}\n',
      'color' => 'COLOR {value}\n',
      'dropdown' => 'MODE {value}\n',
      _ => '',
    };
    return DashboardWidgetConfig(
      id: const Uuid().v4(),
      type: type,
      order: y * 2 + x ~/ 3,
      label: label,
      icon: _widgetIconName(type),
      x: x,
      y: y,
      width: 3,
      height: 1,
      commandTemplate: commandTemplate,
      releaseCommandTemplate: type == 'button' ? 'COMMAND 0\n' : '',
      stopCommandTemplate: type == 'button' || type == 'joystick'
          ? 'STOP\n'
          : type == 'phoneSensor'
          ? 'STOP\n'
          : '',
      dataBinding:
          const {'value', 'gauge', 'progress', 'led', 'chart'}.contains(type)
          ? 'value'
          : '',
      phoneSensorSource: 'tilt',
      voiceCommandMappings: type == 'phoneSensor'
          ? const {
              'forward': 'DRIVE 0,1\n',
              'backward': 'DRIVE 0,-1\n',
              'left': 'DRIVE -1,0\n',
              'right': 'DRIVE 1,0\n',
              'stop': 'STOP\n',
            }
          : const {},
    );
  }

  static const _widgetTypes = [
    'button',
    'switch',
    'slider',
    'joystick',
    'dpad',
    'text',
    'color',
    'dropdown',
    'value',
    'gauge',
    'progress',
    'led',
    'chart',
    'log',
    'phoneSensor',
  ];

  String _widgetLabel(String type) => switch (type) {
    'button' => 'Button',
    'switch' => 'Switch',
    'slider' => 'Slider',
    'joystick' => 'Joystick',
    'dpad' => 'D-Pad',
    'text' => 'Text command',
    'color' => 'Color picker',
    'dropdown' => 'Mode selector',
    'value' => 'Value label',
    'gauge' => 'Gauge',
    'progress' => 'Progress bar',
    'led' => 'LED indicator',
    'chart' => 'Chart',
    'log' => 'Log box',
    'phoneSensor' => 'Phone Sensor',
    _ => type,
  };

  String _widgetIconName(String type) => switch (type) {
    'button' || 'switch' || 'led' => 'light',
    'slider' || 'gauge' || 'progress' => 'speed',
    'joystick' || 'dpad' => 'gamepad',
    'text' || 'log' => 'terminal',
    'phoneSensor' => 'gamepad',
    'color' => 'palette',
    'chart' => 'show_chart',
    _ => 'tune',
  };

  IconData _widgetIcon(String type) => switch (_widgetIconName(type)) {
    'light' => Icons.lightbulb_outline,
    'speed' => Icons.speed,
    'gamepad' => Icons.gamepad,
    'terminal' => Icons.terminal,
    'palette' => Icons.palette_outlined,
    'show_chart' => Icons.show_chart,
    _ => Icons.tune,
  };

  String _connectLabel(Project project) =>
      project.connectionProfile?.type == ConnectionType.mock
      ? 'Connect Mock'
      : project.connectionProfile == null
      ? 'Connect Mock'
      : 'Connect saved device';

  Future<void> _connect(Project project) async {
    final manager = ref.read(connectionManagerProvider.notifier);
    final profile =
        project.connectionProfile ??
        const ConnectionProfile(type: ConnectionType.mock);
    final isMock = profile.type == ConnectionType.mock;
    final protocolSettings = isMock
        ? const ProtocolSettings(
            parserType: ProtocolParserType.jsonLines,
            jsonUnits: {'value': 'C'},
          )
        : project.protocolSettings;
    try {
      await manager.connect(
        project.id,
        profile,
        protocolSettings: protocolSettings,
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not connect dashboard project "${project.name}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not connect: $error')));
      }
    }
  }

  Future<void> _disconnect(String projectId) async {
    try {
      await ref.read(connectionManagerProvider.notifier).disconnect(projectId);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not disconnect dashboard project "$projectId".',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not disconnect: $error')));
      }
    }
  }

  Future<void> _emergencyStop(String projectId) async {
    try {
      await ref
          .read(connectionManagerProvider.notifier)
          .emergencyStop(projectId);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not send the dashboard emergency stop for "$projectId".',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Emergency STOP failed: $error')),
        );
      }
    }
  }

  List<Uint8List> _stopCommandsFor(Project project) {
    final layout = project.dashboardLayout;
    final widgets = [
      ...layout.widgets,
      for (final page in layout.pages) ...page.widgets,
    ];
    final uniqueTemplates = <String, DashboardWidgetConfig>{};
    for (final widget in widgets) {
      final template = widget.stopCommandTemplate.trim();
      if (template.isNotEmpty) {
        uniqueTemplates.putIfAbsent(
          '${widget.commandFormat}:$template',
          () => widget,
        );
      }
    }
    return [
      for (final entry in uniqueTemplates.entries)
        _buildCommand(
          project,
          entry.value.copyWith(
            commandTemplate: entry.key.substring(entry.key.indexOf(':') + 1),
          ),
          const {'value': 0, 'x': 0, 'y': 0, 'direction': 'stop', 'text': ''},
        ),
    ];
  }

  Future<void> _sendCommand(
    DashboardWidgetConfig config,
    Map<String, Object?> variables,
  ) async {
    final manager = ref.read(connectionManagerProvider.notifier);
    final project = await ref.read(projectProvider(widget.projectId).future);
    if (project == null) throw StateError('The project was deleted.');
    final bytes = _buildCommand(project, config, variables);
    try {
      await manager.send(widget.projectId, bytes);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not send dashboard command for "${config.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Command failed: $error')));
      }
    }
  }

  Uint8List _buildCommand(
    Project project,
    DashboardWidgetConfig config,
    Map<String, Object?> variables,
  ) {
    return switch (config.commandFormat) {
      'plainText' => const PlainTextCommandBuilder().build(variables),
      'json' => const JsonCommandBuilder().build(variables),
      'binary' => BinaryFrameCommandBuilder(
        project.protocolSettings.binary,
      ).build(variables),
      _ => TemplateCommandBuilder(config.commandTemplate).build(variables),
    };
  }

  void _subscribeToParsedData() {
    if (_listening || !mounted) return;
    _listening = true;
    _parsedSubscription = ref
        .read(connectionManagerProvider.notifier)
        .watchParsedData(widget.projectId)
        .listen(
          (parsed) {
            if (!mounted) return;
            setState(() {
              _values[parsed.name] = parsed;
              _log.add(
                '${parsed.timestamp.toLocal().toIso8601String()} '
                '${parsed.name}: ${parsed.value}'
                '${parsed.unit.isEmpty ? '' : ' ${parsed.unit}'}',
              );
              if (_log.length > 100) _log.removeAt(0);
            });
          },
          onError: (Object error, StackTrace stackTrace) {
            appLogger.e(
              'Parsed data stream failed for "${widget.projectId}".',
              error: error,
              stackTrace: stackTrace,
            );
          },
        );
  }

  Future<void> _setLandscapeLock(bool enabled) async {
    try {
      await SystemChrome.setPreferredOrientations(
        enabled
            ? const [
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : _allOrientations,
      );
      if (mounted) setState(() => _landscapeLocked = enabled);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not change dashboard orientation.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change orientation: $error')),
        );
      }
    }
  }

  Future<void> _restoreOrientations() async {
    try {
      await SystemChrome.setPreferredOrientations(_allOrientations);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not restore the default device orientations.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static const _sampleWidgets = <DashboardWidgetConfig>[
    DashboardWidgetConfig(
      id: 'sample-button',
      type: 'button',
      order: 0,
      x: 0,
      y: 0,
      width: 3,
      label: 'Motor',
      icon: 'power',
      commandTemplate: 'MOTOR {value}\n',
      releaseCommandTemplate: 'MOTOR 0\n',
      stopCommandTemplate: 'STOP\n',
      repeatIntervalMs: 200,
    ),
    DashboardWidgetConfig(
      id: 'sample-switch',
      type: 'switch',
      order: 1,
      x: 3,
      y: 0,
      width: 3,
      label: 'LED',
      icon: 'light',
      commandTemplate: 'LED {value}\n',
    ),
    DashboardWidgetConfig(
      id: 'sample-slider',
      type: 'slider',
      order: 2,
      x: 0,
      y: 1,
      width: 3,
      label: 'Speed',
      icon: 'speed',
      commandTemplate: 'SPEED {value}\n',
      minValue: 0,
      maxValue: 100,
      step: 1,
      rateLimitMs: 100,
    ),
    DashboardWidgetConfig(
      id: 'sample-joystick',
      type: 'joystick',
      order: 3,
      x: 3,
      y: 1,
      width: 3,
      label: 'Drive',
      icon: 'gamepad',
      commandTemplate: 'DRIVE {x},{y}\n',
      stopCommandTemplate: 'STOP\n',
      deadZone: 0.15,
      rateLimitMs: 80,
    ),
    DashboardWidgetConfig(
      id: 'sample-dpad',
      type: 'dpad',
      order: 4,
      x: 0,
      y: 2,
      width: 3,
      label: 'Direction',
      icon: 'gamepad',
      commandTemplate: 'DIRECTION {direction}\n',
    ),
    DashboardWidgetConfig(
      id: 'sample-text',
      type: 'text',
      order: 5,
      x: 3,
      y: 2,
      width: 3,
      label: 'Command box',
      icon: 'terminal',
      commandTemplate: '{text}\n',
    ),
    DashboardWidgetConfig(
      id: 'sample-color',
      type: 'color',
      order: 6,
      x: 0,
      y: 3,
      width: 3,
      label: 'Color',
      icon: 'palette',
      commandTemplate: 'COLOR {value}\n',
    ),
    DashboardWidgetConfig(
      id: 'sample-dropdown',
      type: 'dropdown',
      order: 7,
      x: 3,
      y: 3,
      width: 3,
      label: 'Mode',
      icon: 'toggle',
      commandTemplate: 'MODE {value}\n',
      options: ['manual', 'auto', 'off'],
    ),
    DashboardWidgetConfig(
      id: 'sample-value',
      type: 'value',
      order: 8,
      x: 0,
      y: 4,
      width: 3,
      label: 'Temperature',
      icon: 'thermostat',
      dataBinding: 'value',
      unit: 'C',
    ),
    DashboardWidgetConfig(
      id: 'sample-gauge',
      type: 'gauge',
      order: 9,
      x: 3,
      y: 4,
      width: 3,
      label: 'Sensor gauge',
      icon: 'speed',
      dataBinding: 'value',
      unit: 'C',
      minValue: 0,
      maxValue: 50,
    ),
    DashboardWidgetConfig(
      id: 'sample-progress',
      type: 'progress',
      order: 10,
      x: 0,
      y: 5,
      width: 3,
      label: 'Sensor level',
      icon: 'speed',
      dataBinding: 'value',
      unit: 'C',
      minValue: 0,
      maxValue: 50,
    ),
    DashboardWidgetConfig(
      id: 'sample-led',
      type: 'led',
      order: 11,
      x: 3,
      y: 5,
      width: 3,
      label: 'Sensor status',
      icon: 'light',
      dataBinding: 'value',
    ),
    DashboardWidgetConfig(
      id: 'sample-chart',
      type: 'chart',
      order: 12,
      x: 0,
      y: 6,
      width: 3,
      label: 'Live chart',
      icon: 'show_chart',
      dataBinding: 'value',
    ),
    DashboardWidgetConfig(
      id: 'sample-log',
      type: 'log',
      order: 13,
      x: 3,
      y: 6,
      width: 3,
      label: 'Data log',
      icon: 'terminal',
    ),
  ];
}

class _ResizeHandle extends StatefulWidget {
  const _ResizeHandle({
    required this.cellWidth,
    required this.rowHeight,
    required this.onResize,
  });

  final double cellWidth;
  final double rowHeight;
  final void Function(int widthDelta, int heightDelta) onResize;

  @override
  State<_ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<_ResizeHandle> {
  final GlobalKey _handleKey = GlobalKey();
  Offset? _dragOrigin;

  @override
  Widget build(BuildContext context) => Draggable<int>(
    key: const Key('dashboard-resize-handle'),
    data: 1,
    feedback: const Material(
      color: Colors.transparent,
      child: Icon(Icons.open_in_full, size: 24),
    ),
    onDragStarted: () {
      final renderObject = _handleKey.currentContext?.findRenderObject();
      if (renderObject is RenderBox) {
        _dragOrigin = renderObject.localToGlobal(Offset.zero);
      }
    },
    onDragEnd: (details) {
      final origin = _dragOrigin;
      _dragOrigin = null;
      if (origin == null) return;
      final delta = details.offset - origin;
      final widthDelta = (delta.dx / (widget.cellWidth / 2)).truncate();
      final heightDelta = (delta.dy / (widget.rowHeight / 2)).truncate();
      if (widthDelta != 0 || heightDelta != 0) {
        widget.onResize(widthDelta, heightDelta);
      }
    },
    child: SizedBox(
      key: _handleKey,
      width: 30,
      height: 30,
      child: const Icon(Icons.open_in_full, size: 18),
    ),
  );
}

class _DashboardGridPainter extends CustomPainter {
  const _DashboardGridPainter({
    required this.columns,
    required this.rowHeight,
    required this.color,
  });

  final int columns;
  final double rowHeight;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    final cellWidth = size.width / columns;
    for (var column = 0; column <= columns; column++) {
      final x = column * cellWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var row = 0; row * rowHeight <= size.height; row++) {
      final y = row * rowHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashboardGridPainter oldDelegate) =>
      columns != oldDelegate.columns ||
      rowHeight != oldDelegate.rowHeight ||
      color != oldDelegate.color;
}
