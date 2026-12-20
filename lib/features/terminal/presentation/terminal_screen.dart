import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../connections/domain/connection_status.dart';
import '../../connections/domain/device_connection.dart' as connection;
import '../../connections/providers/connection_providers.dart';
import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/domain/models/project.dart';
import '../../projects/providers/project_providers.dart';
import '../../protocol/domain/protocol_settings.dart';
import '../domain/terminal_codec.dart';

enum _TerminalDirection { rx, tx, system }

enum _TerminalDirectionFilter { all, rx, tx }

class _TerminalEntry {
  _TerminalEntry({
    required this.timestamp,
    required this.direction,
    this.bytes,
    this.message = '',
    this.truncatedBytes = 0,
  });

  final DateTime timestamp;
  final _TerminalDirection direction;
  final Uint8List? bytes;
  final String message;
  final int truncatedBytes;
  String? _asciiCache;
  String? _hexCache;

  String content(TerminalDataMode mode) {
    if (bytes == null) return message;
    final cached = mode == TerminalDataMode.ascii ? _asciiCache : _hexCache;
    final decoded = cached ?? TerminalCodec.decode(bytes!, mode);
    if (mode == TerminalDataMode.ascii) {
      _asciiCache = decoded;
    } else {
      _hexCache = decoded;
    }
    return truncatedBytes == 0
        ? decoded
        : '$decoded\n[… $truncatedBytes bytes omitted from this chunk]';
  }
}

class TerminalScreen extends ConsumerStatefulWidget {
  const TerminalScreen({required this.projectId, super.key});

  final String projectId;

  @override
  ConsumerState<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends ConsumerState<TerminalScreen> {
  static const _maxLogEntries = 1800;
  static const _maxPendingChunks = 512;
  static const _maxPendingBytes = 1024 * 1024;
  static const _maxChunkBytes = 4096;
  static const _flushBatchSize = 256;

  final _scrollController = ScrollController();
  final _sendController = TextEditingController();
  final _searchController = TextEditingController();
  final Queue<_TerminalEntry> _pendingRx = Queue<_TerminalEntry>();
  final List<_TerminalEntry> _entries = [];
  final List<String> _sendHistory = [];
  StreamSubscription<Uint8List>? _rxSubscription;
  Timer? _flushTimer;
  String? _quickCommandsLoadedFor;
  List<String> _quickCommands = [];
  TerminalDataMode _sendMode = TerminalDataMode.ascii;
  TerminalDataMode _displayMode = TerminalDataMode.ascii;
  TerminalLineEnding _lineEnding = TerminalLineEnding.newline;
  _TerminalDirectionFilter _directionFilter = _TerminalDirectionFilter.all;
  int _pendingBytes = 0;
  int _droppedChunks = 0;
  bool _autoScroll = true;

  @override
  void didUpdateWidget(covariant TerminalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId == widget.projectId) return;
    unawaited(_rxSubscription?.cancel());
    _rxSubscription = null;
    _quickCommandsLoadedFor = null;
    _quickCommands = [];
    _entries.clear();
    _pendingRx.clear();
    _pendingBytes = 0;
    _droppedChunks = 0;
  }

  @override
  void dispose() {
    unawaited(_rxSubscription?.cancel());
    _flushTimer?.cancel();
    _scrollController.dispose();
    _sendController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(connectionManagerProvider, (previous, next) {
      final oldState = previous?[widget.projectId]?.state;
      final newState = next[widget.projectId]?.state;
      if (newState == connection.ConnectionState.connected &&
          oldState != newState) {
        _subscribeToRawData();
      } else if (newState != connection.ConnectionState.connected) {
        unawaited(_rxSubscription?.cancel());
        _rxSubscription = null;
      }
    });

    final status = ref.watch(connectionManagerProvider)[widget.projectId];
    if (status?.state == connection.ConnectionState.connected &&
        _rxSubscription == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _subscribeToRawData();
      });
    }

    final project = ref.watch(projectProvider(widget.projectId));
    return project.when(
      data: (value) {
        if (value == null) {
          return const MakerHubScaffold(
            title: 'Terminal',
            selectedIndex: 0,
            child: Center(child: Text('Project not found.')),
          );
        }
        _seedQuickCommands(value);
        return MakerHubScaffold(
          title: 'Terminal',
          selectedIndex: 0,
          child: _buildTerminal(value, status),
        );
      },
      loading: () => const MakerHubScaffold(
        title: 'Terminal',
        selectedIndex: 0,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => MakerHubScaffold(
        title: 'Terminal',
        selectedIndex: 0,
        child: Center(child: Text('Could not load project: $error')),
      ),
    );
  }

  Widget _buildTerminal(Project project, ProjectConnectionStatus? status) {
    final isConnected = status?.state == connection.ConnectionState.connected;
    final isBusy =
        status?.state == connection.ConnectionState.connecting ||
        status?.state == connection.ConnectionState.disconnecting ||
        status?.state == connection.ConnectionState.reconnecting;
    final availableHeight = MediaQuery.sizeOf(context).height;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                project.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: 'Back to project dashboard',
              onPressed: context.pop,
              icon: const Icon(Icons.dashboard_outlined),
            ),
          ],
        ),
        _buildConnectionCard(project, status, isConnected, isBusy),
        const SizedBox(height: 8),
        _buildQuickCommands(project),
        const SizedBox(height: 8),
        _buildConsoleToolbar(),
        const SizedBox(height: 8),
        SizedBox(
          height: (availableHeight * 0.39).clamp(240.0, 420.0),
          child: _buildConsole(),
        ),
        const SizedBox(height: 8),
        _buildSendPanel(),
      ],
    );
  }

  Widget _buildConnectionCard(
    Project project,
    ProjectConnectionStatus? status,
    bool isConnected,
    bool isBusy,
  ) => Card(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final stateName = status?.state.name ?? 'disconnected';
        final stateLabel =
            '${stateName[0].toUpperCase()}${stateName.substring(1)}';
        final description =
            status?.lastMessage ??
            project.connectionProfile?.type.label ??
            'No connection profile — Connect Mock is available.';
        final action = FilledButton.tonalIcon(
          onPressed: isBusy
              ? null
              : isConnected
              ? () => _disconnect(project.id)
              : () => _connect(project),
          icon: Icon(isConnected ? Icons.link_off : Icons.link),
          label: Text(isConnected ? 'Disconnect' : _connectLabel(project)),
        );

        if (compact) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isConnected ? Icons.link : Icons.link_off,
                      color: isConnected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        stateLabel,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Text(description),
                ),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: action),
              ],
            ),
          );
        }

        return ListTile(
          leading: Icon(
            isConnected ? Icons.link : Icons.link_off,
            color: isConnected ? Theme.of(context).colorScheme.primary : null,
          ),
          title: Text(stateLabel),
          subtitle: Text(description),
          trailing: action,
        );
      },
    ),
  );

  Widget _buildQuickCommands(Project project) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Quick commands',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                key: const Key('terminal-add-quick-command'),
                tooltip: 'Add quick command',
                onPressed: () => _addQuickCommand(project),
                icon: const Icon(Icons.add),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (_quickCommands.isEmpty)
            const Text('Save frequently used commands here.')
          else
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final command in _quickCommands)
                  InputChip(
                    key: Key('terminal-quick-$command'),
                    label: Text(command, maxLines: 1),
                    tooltip: 'Load command into the send box',
                    onPressed: () => _loadCommand(command),
                    onDeleted: () => _removeQuickCommand(project, command),
                  ),
              ],
            ),
        ],
      ),
    ),
  );

  Widget _buildConsoleToolbar() => Column(
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final search = TextField(
            key: const Key('terminal-search'),
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Filter console',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
              isDense: true,
              border: const OutlineInputBorder(),
            ),
          );
          final directionFilter = DropdownButton<_TerminalDirectionFilter>(
            key: const Key('terminal-direction-filter'),
            value: _directionFilter,
            onChanged: (value) {
              if (value != null) setState(() => _directionFilter = value);
            },
            items: const [
              DropdownMenuItem(
                value: _TerminalDirectionFilter.all,
                child: Text('All'),
              ),
              DropdownMenuItem(
                value: _TerminalDirectionFilter.rx,
                child: Text('RX'),
              ),
              DropdownMenuItem(
                value: _TerminalDirectionFilter.tx,
                child: Text('TX'),
              ),
            ],
          );

          if (constraints.maxWidth < 440) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                search,
                Align(alignment: Alignment.centerRight, child: directionFilter),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: search),
              const SizedBox(width: 8),
              directionFilter,
            ],
          );
        },
      ),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('View'),
              const SizedBox(width: 6),
              _modeChoice(
                label: 'ASCII',
                selected: _displayMode == TerminalDataMode.ascii,
                onSelected: () =>
                    setState(() => _displayMode = TerminalDataMode.ascii),
              ),
              const SizedBox(width: 4),
              _modeChoice(
                label: 'HEX',
                selected: _displayMode == TerminalDataMode.hex,
                onSelected: () =>
                    setState(() => _displayMode = TerminalDataMode.hex),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Auto-scroll'),
              Switch.adaptive(
                key: const Key('terminal-auto-scroll'),
                value: _autoScroll,
                onChanged: (value) => setState(() => _autoScroll = value),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Copy visible log',
            onPressed: _filteredEntries.isEmpty ? null : _copyVisibleLog,
            icon: const Icon(Icons.copy),
          ),
          IconButton(
            tooltip: 'Save log to file',
            onPressed: _entries.isEmpty ? null : _saveLog,
            icon: const Icon(Icons.save_alt),
          ),
          IconButton(
            tooltip: 'Clear console',
            onPressed: _entries.isEmpty && _pendingRx.isEmpty
                ? null
                : _clearLog,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
    ],
  );

  Widget _modeChoice({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onSelected(),
    visualDensity: VisualDensity.compact,
  );

  Widget _buildConsole() {
    final entries = _filteredEntries;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: entries.isEmpty
          ? Center(
              child: Text(
                _entries.isEmpty
                    ? 'Waiting for incoming data…'
                    : 'No entries match this filter.',
              ),
            )
          : ListView.builder(
              key: const Key('terminal-console'),
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final color = switch (entry.direction) {
                  _TerminalDirection.rx => const Color(0xff74d69a),
                  _TerminalDirection.tx => const Color(0xffffb74d),
                  _TerminalDirection.system => Theme.of(
                    context,
                  ).colorScheme.error,
                };
                final direction = switch (entry.direction) {
                  _TerminalDirection.rx => 'RX',
                  _TerminalDirection.tx => 'TX',
                  _TerminalDirection.system => 'SYS',
                };
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatTime(entry.timestamp),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 26,
                        child: Text(
                          direction,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          entry.content(_displayMode),
                          maxLines: 12,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSendPanel() => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Send', style: Theme.of(context).textTheme.titleSmall),
              _modeChoice(
                label: 'ASCII',
                selected: _sendMode == TerminalDataMode.ascii,
                onSelected: () =>
                    setState(() => _sendMode = TerminalDataMode.ascii),
              ),
              _modeChoice(
                label: 'HEX',
                selected: _sendMode == TerminalDataMode.hex,
                onSelected: () =>
                    setState(() => _sendMode = TerminalDataMode.hex),
              ),
              DropdownButton<TerminalLineEnding>(
                key: const Key('terminal-line-ending'),
                value: _lineEnding,
                onChanged: (value) {
                  if (value != null) setState(() => _lineEnding = value);
                },
                items: TerminalLineEnding.values
                    .map(
                      (ending) => DropdownMenuItem(
                        value: ending,
                        child: Text(ending.label),
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('terminal-send-input'),
                  controller: _sendController,
                  minLines: 1,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.none,
                  onSubmitted: (_) => unawaited(_send()),
                  decoration: InputDecoration(
                    hintText: _sendMode == TerminalDataMode.ascii
                        ? 'Type a command'
                        : 'Enter bytes, e.g. 48 69 0A',
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Recent sends',
                enabled: _sendHistory.isNotEmpty,
                onSelected: _loadCommand,
                itemBuilder: (context) => [
                  for (final command in _sendHistory)
                    PopupMenuItem(value: command, child: Text(command)),
                ],
                icon: const Icon(Icons.history),
              ),
              FilledButton.icon(
                key: const Key('terminal-send'),
                onPressed: _send,
                icon: const Icon(Icons.send),
                label: const Text('Send'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  List<_TerminalEntry> get _filteredEntries {
    final query = _searchController.text.trim().toLowerCase();
    return _entries
        .where((entry) {
          final directionMatches = switch (_directionFilter) {
            _TerminalDirectionFilter.all => true,
            _TerminalDirectionFilter.rx =>
              entry.direction == _TerminalDirection.rx,
            _TerminalDirectionFilter.tx =>
              entry.direction == _TerminalDirection.tx,
          };
          return directionMatches &&
              (query.isEmpty ||
                  entry.content(_displayMode).toLowerCase().contains(query));
        })
        .toList(growable: false);
  }

  void _subscribeToRawData() {
    if (_rxSubscription != null || !mounted) return;
    _rxSubscription = ref
        .read(connectionManagerProvider.notifier)
        .watchRawData(widget.projectId)
        .listen(
          _enqueueIncoming,
          onError: (Object error, StackTrace stackTrace) {
            appLogger.e(
              'Terminal receive stream failed for "${widget.projectId}".',
              error: error,
              stackTrace: stackTrace,
            );
            _appendSystemMessage('Receive error: $error');
          },
        );
  }

  void _enqueueIncoming(Uint8List bytes) {
    final length = bytes.length;
    final storedLength = length.clamp(0, _maxChunkBytes);
    final entry = _TerminalEntry(
      timestamp: DateTime.now(),
      direction: _TerminalDirection.rx,
      bytes: Uint8List.fromList(bytes.sublist(0, storedLength)),
      truncatedBytes: length - storedLength,
    );
    while (_pendingRx.isNotEmpty &&
        (_pendingRx.length >= _maxPendingChunks ||
            _pendingBytes + storedLength > _maxPendingBytes)) {
      _pendingBytes -= _pendingRx.removeFirst().bytes!.length;
      _droppedChunks++;
    }
    _pendingRx.addLast(entry);
    _pendingBytes += storedLength;
    _flushTimer ??= Timer(const Duration(milliseconds: 40), _flushIncoming);
  }

  void _flushIncoming() {
    _flushTimer = null;
    if (!mounted || (_pendingRx.isEmpty && _droppedChunks == 0)) return;
    final batch = <_TerminalEntry>[];
    if (_droppedChunks > 0) {
      batch.add(
        _TerminalEntry(
          timestamp: DateTime.now(),
          direction: _TerminalDirection.system,
          message: '$_droppedChunks incoming chunks dropped (buffer limit).',
        ),
      );
      _droppedChunks = 0;
    }
    for (
      var index = 0;
      index < _flushBatchSize && _pendingRx.isNotEmpty;
      index++
    ) {
      final entry = _pendingRx.removeFirst();
      _pendingBytes -= entry.bytes!.length;
      batch.add(entry);
    }
    _entries.addAll(batch);
    if (_entries.length > _maxLogEntries) {
      _entries.removeRange(0, _entries.length - _maxLogEntries);
    }
    setState(() {});
    _scrollToEndIfEnabled();
    if (_pendingRx.isNotEmpty || _droppedChunks > 0) {
      _flushTimer = Timer(const Duration(milliseconds: 40), _flushIncoming);
    }
  }

  Future<void> _send() async {
    final input = _sendController.text;
    final Uint8List bytes;
    try {
      bytes = TerminalCodec.encode(input, _sendMode, _lineEnding);
    } on FormatException catch (error) {
      _showMessage(error.message);
      return;
    }
    if (bytes.isEmpty) {
      _showMessage('Enter data to send.');
      return;
    }
    try {
      await ref
          .read(connectionManagerProvider.notifier)
          .send(widget.projectId, bytes);
      if (!mounted) return;
      final command = input.trim();
      if (command.isNotEmpty) {
        _sendHistory.remove(command);
        _sendHistory.insert(0, command);
        if (_sendHistory.length > 30) _sendHistory.removeLast();
      }
      _addSentEntry(bytes);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not send terminal data for "${widget.projectId}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not send: $error');
    }
  }

  void _addSentEntry(Uint8List bytes) {
    setState(() {
      _entries.add(
        _TerminalEntry(
          timestamp: DateTime.now(),
          direction: _TerminalDirection.tx,
          bytes: Uint8List.fromList(bytes),
        ),
      );
      if (_entries.length > _maxLogEntries) {
        _entries.removeRange(0, _entries.length - _maxLogEntries);
      }
    });
    _scrollToEndIfEnabled();
  }

  void _appendSystemMessage(String message) {
    if (!mounted) return;
    setState(() {
      _entries.add(
        _TerminalEntry(
          timestamp: DateTime.now(),
          direction: _TerminalDirection.system,
          message: message,
        ),
      );
      if (_entries.length > _maxLogEntries) {
        _entries.removeRange(0, _entries.length - _maxLogEntries);
      }
    });
  }

  void _scrollToEndIfEnabled() {
    if (!_autoScroll) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _connect(Project project) async {
    final profile =
        project.connectionProfile ??
        const ConnectionProfile(type: ConnectionType.mock);
    final settings = profile.type == ConnectionType.mock
        ? const ProtocolSettings(
            parserType: ProtocolParserType.jsonLines,
            jsonUnits: {'value': 'C'},
          )
        : project.protocolSettings;
    try {
      await ref
          .read(connectionManagerProvider.notifier)
          .connect(project.id, profile, protocolSettings: settings);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not connect terminal project "${project.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not connect: $error');
    }
  }

  Future<void> _disconnect(String projectId) async {
    try {
      await ref.read(connectionManagerProvider.notifier).disconnect(projectId);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not disconnect terminal project "$projectId".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not disconnect: $error');
    }
  }

  Future<void> _copyVisibleLog() async {
    final text = _renderEntries(_filteredEntries);
    try {
      await Clipboard.setData(ClipboardData(text: text));
      _showMessage('Visible terminal log copied.');
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not copy terminal log.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not copy log: $error');
    }
  }

  Future<void> _saveLog() async {
    try {
      final bytes = Uint8List.fromList(utf8.encode(_renderEntries(_entries)));
      final destination = await FilePicker.saveFile(
        fileName:
            'zeroone-terminal-${DateTime.now().millisecondsSinceEpoch}.txt',
        bytes: bytes,
        mimeType: 'text/plain',
        dialogTitle: 'Save terminal log',
      );
      if (destination != null && mounted) {
        _showMessage('Log saved to $destination');
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save terminal log.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not save log: $error');
    }
  }

  Future<void> _addQuickCommand(Project project) async {
    final command = await showDialog<String>(
      context: context,
      builder: (_) => const _QuickCommandDialog(),
    );
    if (command == null || !mounted) return;
    final trimmed = command.trim();
    if (trimmed.isEmpty) {
      _showMessage('Quick commands cannot be empty.');
      return;
    }
    if (trimmed.length > 120) {
      _showMessage('Quick commands must be 120 characters or fewer.');
      return;
    }

    if (_quickCommands.contains(trimmed)) {
      _showMessage('That quick command is already saved.');
      return;
    }
    if (_quickCommands.length >= 30) {
      _showMessage('A project can have at most 30 quick commands.');
      return;
    }
    await _saveQuickCommands(project, [..._quickCommands, trimmed]);
  }

  Future<void> _removeQuickCommand(Project project, String command) async {
    await _saveQuickCommands(
      project,
      _quickCommands.where((value) => value != command).toList(),
    );
  }

  Future<void> _saveQuickCommands(
    Project project,
    List<String> commands,
  ) async {
    final previous = _quickCommands;
    setState(() => _quickCommands = commands);
    try {
      await ref
          .read(projectRepositoryProvider)
          .update(
            project.copyWith(
              terminalQuickCommands: commands,
              updatedAt: DateTime.now(),
            ),
          );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save terminal quick commands for "${project.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() => _quickCommands = previous);
      _showMessage('Could not save quick commands: $error');
    }
  }

  void _loadCommand(String command) {
    setState(() => _sendMode = TerminalDataMode.ascii);
    _sendController
      ..text = command
      ..selection = TextSelection.collapsed(offset: command.length);
  }

  void _seedQuickCommands(Project project) {
    if (_quickCommandsLoadedFor == project.id) return;
    _quickCommandsLoadedFor = project.id;
    _quickCommands = List.of(project.terminalQuickCommands);
  }

  void _clearLog() {
    _flushTimer?.cancel();
    _flushTimer = null;
    setState(() {
      _entries.clear();
      _pendingRx.clear();
      _pendingBytes = 0;
      _droppedChunks = 0;
    });
  }

  String _renderEntries(List<_TerminalEntry> entries) => entries
      .map((entry) {
        final direction = switch (entry.direction) {
          _TerminalDirection.rx => 'RX',
          _TerminalDirection.tx => 'TX',
          _TerminalDirection.system => 'SYS',
        };
        return '${entry.timestamp.toIso8601String()} [$direction] '
            '${entry.content(_displayMode)}';
      })
      .join('\n');

  String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}:'
      '${time.second.toString().padLeft(2, '0')}.'
      '${time.millisecond.toString().padLeft(3, '0')}';

  String _connectLabel(Project project) =>
      project.connectionProfile?.type == ConnectionType.mock
      ? 'Connect Mock'
      : project.connectionProfile == null
      ? 'Connect Mock'
      : 'Connect';

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _QuickCommandDialog extends StatefulWidget {
  const _QuickCommandDialog();

  @override
  State<_QuickCommandDialog> createState() => _QuickCommandDialogState();
}

class _QuickCommandDialogState extends State<_QuickCommandDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add quick command'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      minLines: 1,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Command text',
        border: OutlineInputBorder(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('Save'),
      ),
    ],
  );
}
