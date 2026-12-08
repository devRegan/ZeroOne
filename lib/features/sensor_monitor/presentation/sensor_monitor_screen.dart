import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../connections/domain/connection_status.dart';
import '../../connections/domain/device_connection.dart' as connection;
import '../../connections/providers/connection_providers.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/domain/models/project.dart';
import '../../projects/providers/project_providers.dart';
import '../../protocol/domain/parsed_data.dart';
import '../data/sensor_session_repository.dart';
import '../data/sensor_session_export.dart';
import '../providers/sensor_monitor_providers.dart';

class SensorMonitorScreen extends ConsumerStatefulWidget {
  const SensorMonitorScreen({required this.projectId, super.key});

  final String projectId;

  @override
  ConsumerState<SensorMonitorScreen> createState() =>
      _SensorMonitorScreenState();
}

class _SensorMonitorScreenState extends ConsumerState<SensorMonitorScreen> {
  static const _sampleLimit = 1200;
  static const _recordInterval = Duration(milliseconds: 250);
  static const _seriesColors = [
    Color(0xff00bcd4),
    Color(0xffff9800),
    Color(0xff8bc34a),
    Color(0xffe91e63),
    Color(0xff9575cd),
    Color(0xffffeb3b),
  ];

  final _uuid = const Uuid();
  final Map<String, String> _availableBindings = {};
  final Map<String, ParsedDataValue> _latestValues = {};
  final Map<String, DateTime> _lastRecordedAt = {};
  final List<SensorSample> _liveSamples = [];
  final List<SensorSample> _queuedSamples = [];
  final Set<String> _selectedBindings = {};
  StreamSubscription<ParsedDataValue>? _parsedSubscription;
  Timer? _uiTimer;
  Timer? _recordTimer;
  Timer? _demoTimer;
  Future<void>? _flushOperation;
  Future<List<SensorSession>>? _sessionsFuture;
  SensorSession? _recordingSession;
  SensorSession? _historySession;
  List<SensorSample> _historySamples = const [];
  double? _lowerThreshold;
  double? _upperThreshold;
  double _zoom = 1;
  double _pan = 0;
  int _windowSeconds = 60;
  int _demoSequence = 0;
  bool _chartPaused = false;
  bool _alertIsActive = false;
  bool _flushInProgress = false;
  bool _uiUpdatePending = false;
  bool _bindingsSeeded = false;
  bool _userClearedBindings = false;
  double _scaleStartZoom = 1;

  bool get _isRecording => _recordingSession != null;
  bool get _isHistorical => _historySession != null;

  @override
  void didUpdateWidget(covariant SensorMonitorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId == widget.projectId) return;
    unawaited(_resetForProjectChange());
  }

  Future<void> _resetForProjectChange() async {
    unawaited(_parsedSubscription?.cancel());
    _parsedSubscription = null;
    _demoTimer?.cancel();
    _demoTimer = null;
    if (_isRecording) {
      await _stopRecording();
      if (_isRecording) return;
    }
    if (!mounted) return;
    setState(() {
      _availableBindings.clear();
      _latestValues.clear();
      _lastRecordedAt.clear();
      _liveSamples.clear();
      _queuedSamples.clear();
      _selectedBindings.clear();
      _bindingsSeeded = false;
      _userClearedBindings = false;
      _historySamples = const [];
      _historySession = null;
      _sessionsFuture = ref
          .read(sensorSessionRepositoryProvider)
          .findSessions(widget.projectId);
      _zoom = 1;
      _pan = 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _sessionsFuture = ref
        .read(sensorSessionRepositoryProvider)
        .findSessions(widget.projectId);
  }

  @override
  void dispose() {
    unawaited(_parsedSubscription?.cancel());
    _uiTimer?.cancel();
    _recordTimer?.cancel();
    _demoTimer?.cancel();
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
        unawaited(_parsedSubscription?.cancel());
        _parsedSubscription = null;
      }
    });

    final status = ref.watch(connectionManagerProvider)[widget.projectId];
    if (status?.state == connection.ConnectionState.connected &&
        _parsedSubscription == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _subscribeToParsedData();
      });
    }

    final project = ref.watch(projectProvider(widget.projectId));
    return project.when(
      data: (value) => PopScope(
        canPop: !_isRecording,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) unawaited(_confirmStopAndPop());
        },
        child: MakerHubScaffold(
          title: 'Sensor monitor',
          selectedIndex: 0,
          child: value == null
              ? const Center(child: Text('Project not found.'))
              : _buildMonitor(value, status),
        ),
      ),
      loading: () => const MakerHubScaffold(
        title: 'Sensor monitor',
        selectedIndex: 0,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => MakerHubScaffold(
        title: 'Sensor monitor',
        selectedIndex: 0,
        child: Center(child: Text('Could not load project: $error')),
      ),
    );
  }

  Widget _buildMonitor(Project project, ProjectConnectionStatus? status) {
    _seedBindings(project);
    final samples = _isHistorical ? _historySamples : _liveSamples;
    final visibleSamples = _selectedBindings.isEmpty
        ? samples
        : samples
              .where((sample) => _selectedBindings.contains(sample.name))
              .toList(growable: false);
    final currentName = _selectedBindings.isEmpty
        ? null
        : _selectedBindings.first;
    final current = currentName == null
        ? null
        : _isHistorical
        ? _latestFor(_historySamples, currentName)?.value
        : _latestValues[currentName]?.value;
    final statEnd = _isHistorical && visibleSamples.isNotEmpty
        ? visibleSamples
              .map((sample) => sample.timestamp)
              .reduce((a, b) => a.isAfter(b) ? a : b)
        : DateTime.now();
    final statSamples = visibleSamples
        .where(
          (sample) =>
              sample.name == currentName &&
              sample.timestamp.isAfter(
                statEnd.subtract(Duration(seconds: _windowSeconds)),
              ),
        )
        .toList(growable: false);
    final values = statSamples.map((sample) => sample.value).toList();
    final minValue = values.isEmpty ? 0.0 : values.reduce(math.min);
    final maxValue = values.isEmpty ? 0.0 : values.reduce(math.max);
    final average = values.isEmpty
        ? 0.0
        : values.reduce((sum, value) => sum + value) / values.length;
    final currentNumber = current is num ? current.toDouble() : null;
    final gaugeRatio = currentNumber == null || values.isEmpty
        ? 0.0
        : maxValue == minValue
        ? 0.5
        : ((currentNumber - minValue) / (maxValue - minValue))
              .clamp(0.0, 1.0)
              .toDouble();

    return ListView(
      padding: const EdgeInsets.all(20),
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
        Card(
          child: ListTile(
            leading: Icon(
              status?.state == connection.ConnectionState.connected
                  ? Icons.sensors
                  : Icons.sensors_off,
            ),
            title: Text(
              _demoTimer == null
                  ? 'Connection: ${status?.state.name ?? 'disconnected'}'
                  : 'Simulated ultrasonic stream',
            ),
            subtitle: const Text(
              'Connect a project from its dashboard, or run the built-in demo.',
            ),
            trailing: IconButton(
              tooltip: _demoTimer == null
                  ? 'Start demo data'
                  : 'Stop demo data',
              onPressed: _demoTimer == null ? _startDemo : _stopDemo,
              icon: Icon(_demoTimer == null ? Icons.play_arrow : Icons.stop),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildBindingSelector(project),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isHistorical
                            ? _historySession!.name
                            : 'Live sensor data',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (_isHistorical)
                      TextButton(
                        onPressed: _returnToLive,
                        child: const Text('Live'),
                      ),
                    IconButton(
                      tooltip: _chartPaused ? 'Resume chart' : 'Pause chart',
                      onPressed: () =>
                          setState(() => _chartPaused = !_chartPaused),
                      icon: Icon(_chartPaused ? Icons.play_arrow : Icons.pause),
                    ),
                    PopupMenuButton<int>(
                      tooltip: 'Chart time window',
                      initialValue: _windowSeconds,
                      onSelected: (value) =>
                          setState(() => _windowSeconds = value),
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 15,
                          child: Text('Last 15 seconds'),
                        ),
                        PopupMenuItem(value: 60, child: Text('Last 1 minute')),
                        PopupMenuItem(
                          value: 300,
                          child: Text('Last 5 minutes'),
                        ),
                      ],
                      icon: const Icon(Icons.schedule),
                    ),
                    IconButton(
                      tooltip: 'Reset chart zoom and pan',
                      onPressed: () => setState(() {
                        _zoom = 1;
                        _pan = 0;
                      }),
                      icon: const Icon(Icons.fit_screen),
                    ),
                  ],
                ),
                SizedBox(
                  height: 240,
                  child: visibleSamples.isEmpty
                      ? const Center(child: Text('Waiting for numeric data…'))
                      : _SensorLineChart(
                          samples: visibleSamples,
                          bindings: _selectedBindings.toList(),
                          colors: _seriesColors,
                          windowSeconds: _windowSeconds,
                          zoom: _zoom,
                          pan: _pan,
                          onScaleStart: () => _scaleStartZoom = _zoom,
                          onScaleUpdate: (details, width) {
                            setState(() {
                              _zoom = (_scaleStartZoom / details.scale)
                                  .clamp(0.25, 8.0)
                                  .toDouble();
                              if (width > 0) {
                                _pan =
                                    (_pan - details.focalPointDelta.dx / width)
                                        .clamp(0.0, 1.0)
                                        .toDouble();
                              }
                            });
                          },
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Drag to pan • pinch to zoom • ${_chartPaused ? 'paused' : 'live'}'
                  '${_isRecording ? ' • recording' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Card(
                child: SizedBox(
                  height: 128,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 58,
                        height: 58,
                        child: CircularProgressIndicator(
                          value: currentNumber == null ? 0 : gaugeRatio,
                          strokeWidth: 7,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentNumber == null
                            ? '—'
                            : '${_format(currentNumber)} ${_unitFor(currentName)}',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Card(
                child: SizedBox(
                  height: 128,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _statLine('Min', minValue),
                        _statLine('Max', maxValue),
                        _statLine('Average', average),
                        Text(
                          '${values.length} points in view',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _isHistorical
                      ? null
                      : _isRecording
                      ? _stopRecording
                      : () => _startRecording(project),
                  icon: Icon(
                    _isRecording ? Icons.stop : Icons.fiber_manual_record,
                  ),
                  label: Text(_isRecording ? 'Stop logging' : 'Start logging'),
                ),
                OutlinedButton.icon(
                  onPressed: visibleSamples.isEmpty
                      ? null
                      : () => _shareSamples(
                          visibleSamples,
                          _historySession?.name ?? 'live-sensor-data',
                          'csv',
                        ),
                  icon: const Icon(Icons.table_view),
                  label: const Text('Share CSV'),
                ),
                OutlinedButton.icon(
                  onPressed: visibleSamples.isEmpty
                      ? null
                      : () => _shareSamples(
                          visibleSamples,
                          _historySession?.name ?? 'live-sensor-data',
                          'json',
                        ),
                  icon: const Icon(Icons.data_object),
                  label: const Text('Share JSON'),
                ),
                TextButton.icon(
                  onPressed: _configureThresholds,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(
                    _lowerThreshold == null && _upperThreshold == null
                        ? 'Set alert'
                        : 'Alert configured',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildHistory(),
      ],
    );
  }

  Widget _buildBindingSelector(Project project) {
    final bindings = _availableBindings.keys.toList()..sort();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Data bindings to plot',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (_isRecording)
                  const Text(
                    'locked during logging',
                    style: TextStyle(fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (bindings.isEmpty)
              const Text('Waiting for parsed sensor values…')
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final name in bindings)
                    FilterChip(
                      key: Key('sensor-binding-$name'),
                      label: Text(
                        '$name${_availableBindings[name]!.isEmpty ? '' : ' (${_availableBindings[name]})'}',
                      ),
                      selected: _selectedBindings.contains(name),
                      onSelected: _isRecording
                          ? null
                          : (selected) =>
                                _setBindingSelected(project, name, selected),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistory() => FutureBuilder<List<SensorSession>>(
    future: _sessionsFuture,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.error_outline),
            title: const Text('Could not load saved sessions'),
            subtitle: Text('${snapshot.error}'),
          ),
        );
      }
      final sessions = snapshot.data ?? const <SensorSession>[];
      return Card(
        child: ExpansionTile(
          key: const Key('sensor-session-history'),
          title: Text('Past sessions (${sessions.length})'),
          children: [
            if (snapshot.connectionState == ConnectionState.waiting)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )
            else if (sessions.isEmpty)
              const ListTile(title: Text('No recorded sessions yet.'))
            else
              for (final session in sessions)
                ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(session.name),
                  subtitle: Text(
                    '${_dateTime(session.startedAt)} • '
                    '${session.bindings.join(', ')}',
                  ),
                  onTap: () => _openSession(session),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Export session',
                    onSelected: (format) => _exportSession(session, format),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'csv', child: Text('Share CSV')),
                      PopupMenuItem(value: 'json', child: Text('Share JSON')),
                    ],
                  ),
                ),
          ],
        ),
      );
    },
  );

  Widget _statLine(String label, double? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value == null ? '—' : _format(value)),
      ],
    ),
  );

  void _seedBindings(Project project) {
    if (_bindingsSeeded) return;
    _bindingsSeeded = true;
    if (_availableBindings.isEmpty) {
      final settings = project.protocolSettings;
      switch (settings.parserType.name) {
        case 'line':
          _availableBindings[settings.lineName] = settings.lineUnit;
          if (project.connectionProfile?.type == ConnectionType.mock) {
            _availableBindings['value'] = 'C';
          }
          break;
        case 'keyValue':
          _availableBindings.addAll(settings.keyValueUnits);
          break;
        case 'csv':
          for (var index = 0; index < settings.csvHeaders.length; index++) {
            _availableBindings[settings.csvHeaders[index]] =
                index < settings.csvUnits.length
                ? settings.csvUnits[index]
                : '';
          }
          break;
        case 'jsonLines':
          _availableBindings.addAll(settings.jsonUnits);
          break;
        case 'binary':
          for (final field in settings.binary.fields) {
            _availableBindings[field.name] = field.unit;
          }
      }
      if (project.connectionProfile?.type == ConnectionType.mock) {
        _availableBindings.putIfAbsent('value', () => 'C');
      }
    }
    for (final binding in project.sensorBindings) {
      _availableBindings.putIfAbsent(binding, () => '');
      _selectedBindings.add(binding);
    }
    _userClearedBindings =
        project.sensorBindingsConfigured && project.sensorBindings.isEmpty;
  }

  Future<void> _setBindingSelected(
    Project project,
    String name,
    bool selected,
  ) async {
    final previous = _selectedBindings.toList(growable: false);
    setState(() {
      if (selected) {
        _selectedBindings.add(name);
      } else {
        _selectedBindings.remove(name);
      }
      _userClearedBindings = _selectedBindings.isEmpty;
      _pan = 0;
      _zoom = 1;
    });
    final updated = project.copyWith(
      sensorBindings: _selectedBindings.toList(growable: false),
      sensorBindingsConfigured: true,
      updatedAt: DateTime.now(),
    );
    try {
      await ref.read(projectRepositoryProvider).update(updated);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save sensor bindings for "${project.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _selectedBindings
          ..clear()
          ..addAll(previous);
      });
      _showMessage('Could not save sensor selection: $error');
    }
  }

  void _subscribeToParsedData() {
    if (_parsedSubscription != null || !mounted) return;
    _parsedSubscription = ref
        .read(connectionManagerProvider.notifier)
        .watchParsedData(widget.projectId)
        .listen(
          _handleParsedData,
          onError: (Object error, StackTrace stackTrace) {
            appLogger.e(
              'Sensor data stream failed for "${widget.projectId}".',
              error: error,
              stackTrace: stackTrace,
            );
            _showMessage('Sensor data stream failed: $error');
          },
        );
  }

  void _handleParsedData(ParsedDataValue parsed) {
    final value = parsed.value;
    final number = value is num ? value.toDouble() : double.tryParse('$value');
    if (number == null || !number.isFinite) return;
    _availableBindings[parsed.name] = parsed.unit;
    _latestValues[parsed.name] = parsed;
    if (_selectedBindings.isEmpty && !_userClearedBindings) {
      _selectedBindings.add(parsed.name);
    }

    if (_selectedBindings.contains(parsed.name)) {
      final sample = SensorSample(
        sessionId: _recordingSession?.id ?? '',
        name: parsed.name,
        value: number,
        unit: parsed.unit,
        timestamp: parsed.timestamp,
      );
      if (!_chartPaused || _isRecording) {
        _liveSamples.add(sample);
        if (_liveSamples.length > _sampleLimit) {
          _liveSamples.removeRange(0, _liveSamples.length - _sampleLimit);
        }
      }
      _checkThreshold(number, parsed.name);
      _queueForRecording(sample);
    }
    _scheduleUiUpdate();
  }

  void _queueForRecording(SensorSample sample) {
    final session = _recordingSession;
    if (session == null || !session.bindings.contains(sample.name)) return;
    final previous = _lastRecordedAt[sample.name];
    if (previous != null &&
        sample.timestamp.difference(previous) < _recordInterval) {
      return;
    }
    _lastRecordedAt[sample.name] = sample.timestamp;
    _queuedSamples.add(sample);
  }

  void _scheduleUiUpdate() {
    if (_uiUpdatePending) return;
    _uiUpdatePending = true;
    _uiTimer = Timer(const Duration(milliseconds: 40), () {
      _uiUpdatePending = false;
      if (mounted) setState(() {});
    });
  }

  Future<void> _startRecording(Project project) async {
    if (_selectedBindings.isEmpty) {
      _showMessage('Select at least one numeric data binding to log.');
      return;
    }
    try {
      final now = DateTime.now();
      final session = await ref
          .read(sensorSessionRepositoryProvider)
          .startSession(
            projectId: project.id,
            name: 'Session ${_dateTime(now)}',
            bindings: _selectedBindings.toList(growable: false),
            startedAt: now,
          );
      if (!mounted) return;
      setState(() {
        _historySession = null;
        _recordingSession = session;
        _lastRecordedAt.clear();
      });
      _recordTimer = Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => unawaited(_flushQueuedSamples()),
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not start sensor logging for "${project.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not start logging: $error');
    }
  }

  Future<void> _stopRecording() async {
    final session = _recordingSession;
    if (session == null) return;
    _recordTimer?.cancel();
    _recordTimer = null;
    try {
      await _flushQueuedSamples();
      if (_queuedSamples.isNotEmpty) {
        throw StateError(
          'Some samples could not be saved; logging is still on.',
        );
      }
      await ref.read(sensorSessionRepositoryProvider).finishSession(session.id);
      if (!mounted) return;
      setState(() {
        _recordingSession = null;
        _sessionsFuture = ref
            .read(sensorSessionRepositoryProvider)
            .findSessions(widget.projectId);
      });
      _showMessage('Session saved.');
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not stop sensor session "${session.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not finish logging: $error');
    }
  }

  Future<void> _confirmStopAndPop() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Stop sensor logging?'),
        content: const Text(
          'The current session must be stopped before leaving this screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Stop and leave'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _stopRecording();
    if (mounted && !_isRecording) context.pop();
  }

  Future<void> _flushQueuedSamples() async {
    final session = _recordingSession;
    if (session == null || _queuedSamples.isEmpty) return;
    if (_flushInProgress) {
      await _flushOperation;
      if (_queuedSamples.isNotEmpty) await _flushQueuedSamples();
      return;
    }
    _flushInProgress = true;
    final batch = List<SensorSample>.of(_queuedSamples);
    _queuedSamples.clear();
    final operation = _persistSampleBatch(session, batch);
    _flushOperation = operation;
    await operation;
  }

  Future<void> _persistSampleBatch(
    SensorSession session,
    List<SensorSample> batch,
  ) async {
    try {
      await ref.read(sensorSessionRepositoryProvider).insertSamples(batch);
    } catch (error, stackTrace) {
      _queuedSamples.insertAll(0, batch);
      appLogger.e(
        'Could not save sensor samples for "${session.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not save sensor samples: $error');
    } finally {
      _flushInProgress = false;
      _flushOperation = null;
    }
  }

  Future<void> _openSession(SensorSession session) async {
    try {
      final samples = await ref
          .read(sensorSessionRepositoryProvider)
          .findSamples(session.id);
      if (!mounted) return;
      setState(() {
        _historySession = session;
        _historySamples = samples;
        _selectedBindings.clear();
        _selectedBindings.addAll(session.bindings);
        for (final sample in samples) {
          _availableBindings[sample.name] = sample.unit;
        }
        _pan = 0;
        _zoom = 1;
      });
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not open sensor session "${session.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not open session: $error');
    }
  }

  void _returnToLive() {
    setState(() {
      _historySession = null;
      _historySamples = const [];
      _pan = 0;
      _zoom = 1;
    });
  }

  Future<void> _exportSession(SensorSession session, String format) async {
    try {
      final samples = await ref
          .read(sensorSessionRepositoryProvider)
          .findSamples(session.id);
      await _shareSamples(samples, session.name, format);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not export sensor session "${session.id}".',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not export session: $error');
    }
  }

  Future<void> _shareSamples(
    List<SensorSample> samples,
    String title,
    String format,
  ) async {
    if (_isRecording && !_isHistorical) await _flushQueuedSamples();
    try {
      final content = format == 'csv'
          ? SensorSessionExport.csv(samples)
          : SensorSessionExport.json(samples);
      final directory = await getTemporaryDirectory();
      final safeName = title
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'^-+|-+$'), '');
      final file = File(
        '${directory.path}/sensor-${safeName.isEmpty ? 'session' : safeName}-'
        '${_uuid.v4()}.$format',
      );
      await file.writeAsString(content, encoding: utf8, flush: true);
      final result = await SharePlus.instance.share(
        ShareParams(
          title: 'Export $title',
          files: [
            XFile(
              file.path,
              mimeType: format == 'csv' ? 'text/csv' : 'application/json',
            ),
          ],
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        throw StateError('The system share sheet is unavailable.');
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not share sensor data.',
        error: error,
        stackTrace: stackTrace,
      );
      _showMessage('Could not share data: $error');
    }
  }

  Future<void> _configureThresholds() async {
    final low = TextEditingController(text: _lowerThreshold?.toString() ?? '');
    final high = TextEditingController(text: _upperThreshold?.toString() ?? '');
    final result = await showDialog<(double?, double?)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sensor threshold alert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: low,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Alert below'),
            ),
            TextField(
              controller: high,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Alert above'),
            ),
            const SizedBox(height: 8),
            const Text('Leave either field empty to disable that limit.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, (null, null)),
            child: const Text('Clear'),
          ),
          FilledButton(
            onPressed: () {
              final parsedLow = double.tryParse(low.text);
              final parsedHigh = double.tryParse(high.text);
              if ((low.text.trim().isNotEmpty &&
                      (parsedLow == null || !parsedLow.isFinite)) ||
                  (high.text.trim().isNotEmpty &&
                      (parsedHigh == null || !parsedHigh.isFinite)) ||
                  (parsedLow != null &&
                      parsedHigh != null &&
                      parsedLow >= parsedHigh)) {
                _showMessage('Enter valid limits with lower below upper.');
                return;
              }
              Navigator.pop(dialogContext, (parsedLow, parsedHigh));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    low.dispose();
    high.dispose();
    if (result == null || !mounted) return;
    setState(() {
      _lowerThreshold = result.$1;
      _upperThreshold = result.$2;
      _alertIsActive = false;
    });
  }

  void _checkThreshold(double value, String name) {
    final isOutside =
        (_lowerThreshold != null && value < _lowerThreshold!) ||
        (_upperThreshold != null && value > _upperThreshold!);
    if (!isOutside) {
      _alertIsActive = false;
      return;
    }
    if (_alertIsActive) return;
    _alertIsActive = true;
    unawaited(HapticFeedback.vibrate());
    _showMessage('$name threshold alert: ${_format(value)} ${_unitFor(name)}');
  }

  void _startDemo() {
    _stopDemo();
    setState(() {
      _historySession = null;
      _demoSequence = 0;
      _availableBindings['distance_cm'] = 'cm';
      if (!_userClearedBindings) _selectedBindings.add('distance_cm');
    });
    _demoTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _demoSequence++;
      final seconds = _demoSequence / 10;
      final distance =
          55 + 28 * math.sin(seconds * 0.85) + 4 * math.sin(seconds * 3.1);
      _handleParsedData(
        ParsedDataValue(
          name: 'distance_cm',
          value: double.parse(distance.toStringAsFixed(2)),
          unit: 'cm',
          timestamp: DateTime.now(),
        ),
      );
    });
    setState(() {});
  }

  void _stopDemo() {
    _demoTimer?.cancel();
    _demoTimer = null;
    if (mounted) setState(() {});
  }

  SensorSample? _latestFor(List<SensorSample> samples, String name) {
    for (final sample in samples.reversed) {
      if (sample.name == name) return sample;
    }
    return null;
  }

  String _unitFor(String? name) {
    if (name == null) return '';
    return _availableBindings[name] ?? _latestValues[name]?.unit ?? '';
  }

  String _format(double value) => value.toStringAsFixed(1);

  String _dateTime(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SensorLineChart extends StatelessWidget {
  const _SensorLineChart({
    required this.samples,
    required this.bindings,
    required this.colors,
    required this.windowSeconds,
    required this.zoom,
    required this.pan,
    required this.onScaleStart,
    required this.onScaleUpdate,
  });

  final List<SensorSample> samples;
  final List<String> bindings;
  final List<Color> colors;
  final int windowSeconds;
  final double zoom;
  final double pan;
  final VoidCallback onScaleStart;
  final void Function(ScaleUpdateDetails details, double width) onScaleUpdate;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onScaleStart: (_) => onScaleStart(),
      onScaleUpdate: (details) => onScaleUpdate(details, constraints.maxWidth),
      child: CustomPaint(
        size: Size(constraints.maxWidth, 240),
        painter: _SensorChartPainter(
          samples: samples,
          bindings: bindings,
          colors: colors,
          windowSeconds: windowSeconds,
          zoom: zoom,
          pan: pan,
          gridColor: Theme.of(context).colorScheme.outlineVariant,
          labelColor: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

class _SensorChartPainter extends CustomPainter {
  const _SensorChartPainter({
    required this.samples,
    required this.bindings,
    required this.colors,
    required this.windowSeconds,
    required this.zoom,
    required this.pan,
    required this.gridColor,
    required this.labelColor,
  });

  final List<SensorSample> samples;
  final List<String> bindings;
  final List<Color> colors;
  final int windowSeconds;
  final double zoom;
  final double pan;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 80 || size.height < 80) return;
    const left = 44.0;
    const right = 10.0;
    const top = 10.0;
    const bottom = 22.0;
    final chart = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    final now = samples.isEmpty
        ? DateTime.now()
        : samples
              .map((sample) => sample.timestamp)
              .reduce((a, b) => a.isAfter(b) ? a : b);
    final window = Duration(
      milliseconds: (windowSeconds * 1000 / zoom).round(),
    );
    final end = now.subtract(
      Duration(milliseconds: (window.inMilliseconds * pan).round()),
    );
    final start = end.subtract(window);
    final visible = samples
        .where(
          (sample) =>
              bindings.contains(sample.name) &&
              !sample.timestamp.isBefore(start) &&
              !sample.timestamp.isAfter(end),
        )
        .toList(growable: false);
    final minValue = visible.isEmpty
        ? 0.0
        : visible.map((sample) => sample.value).reduce(math.min);
    final maxValue = visible.isEmpty
        ? 1.0
        : visible.map((sample) => sample.value).reduce(math.max);
    final padding = math.max((maxValue - minValue) * 0.1, 0.5);
    final low = minValue - padding;
    final high = maxValue + padding;
    final yRange = high - low;
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    final textStyle = TextStyle(color: labelColor, fontSize: 10);
    for (var row = 0; row <= 4; row++) {
      final y = chart.top + chart.height * row / 4;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
      final value = high - yRange * row / 4;
      _drawLabel(
        canvas,
        _formatAxis(value),
        Offset(0, y - 6),
        textStyle,
        maxWidth: left - 5,
      );
    }
    for (var column = 0; column <= 4; column++) {
      final x = chart.left + chart.width * column / 4;
      canvas.drawLine(Offset(x, chart.top), Offset(x, chart.bottom), gridPaint);
    }
    if (visible.isEmpty || yRange == 0) return;
    canvas.save();
    canvas.clipRect(chart);
    for (var seriesIndex = 0; seriesIndex < bindings.length; seriesIndex++) {
      final binding = bindings[seriesIndex];
      final points = visible.where((sample) => sample.name == binding).toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      if (points.isEmpty) continue;
      final path = Path();
      for (var index = 0; index < points.length; index++) {
        final point = points[index];
        final x =
            chart.left +
            (point.timestamp.difference(start).inMicroseconds /
                        window.inMicroseconds)
                    .clamp(0.0, 1.0) *
                chart.width;
        final y = chart.bottom - (point.value - low) / yRange * chart.height;
        if (index == 0) {
          path.moveTo(x, y);
        } else {
          final previous = points[index - 1];
          final previousX =
              chart.left +
              (previous.timestamp.difference(start).inMicroseconds /
                          window.inMicroseconds)
                      .clamp(0.0, 1.0) *
                  chart.width;
          final previousY =
              chart.bottom - (previous.value - low) / yRange * chart.height;
          final midpoint = (previousX + x) / 2;
          path.quadraticBezierTo(
            previousX,
            previousY,
            midpoint,
            (previousY + y) / 2,
          );
          path.quadraticBezierTo(midpoint, (previousY + y) / 2, x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[seriesIndex % colors.length]
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();
    var legendX = chart.left;
    for (var index = 0; index < bindings.length; index++) {
      final binding = bindings[index];
      if (!visible.any((sample) => sample.name == binding)) continue;
      final color = colors[index % colors.length];
      canvas.drawLine(
        Offset(legendX, size.height - 8),
        Offset(legendX + 12, size.height - 8),
        Paint()
          ..color = color
          ..strokeWidth = 2,
      );
      legendX += 16;
      final width = _drawLabel(
        canvas,
        binding,
        Offset(legendX, size.height - 15),
        textStyle,
        maxWidth: size.width - legendX,
      );
      legendX += width + 14;
    }
  }

  double _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style, {
    required double maxWidth,
  }) {
    if (maxWidth <= 0) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, offset);
    return painter.width;
  }

  String _formatAxis(double value) =>
      value.toStringAsFixed(value.abs() >= 100 ? 0 : 1);

  @override
  bool shouldRepaint(covariant _SensorChartPainter oldDelegate) =>
      !identical(samples, oldDelegate.samples) ||
      bindings != oldDelegate.bindings ||
      windowSeconds != oldDelegate.windowSeconds ||
      zoom != oldDelegate.zoom ||
      pan != oldDelegate.pan ||
      gridColor != oldDelegate.gridColor ||
      labelColor != oldDelegate.labelColor;
}
