import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../core/navigation/app_route_observer.dart';
import '../../projects/domain/models/dashboard_layout.dart';
import '../domain/phone_input_output_service.dart';
import '../domain/phone_sensor.dart';
import '../providers/phone_input_output_providers.dart';

typedef PhoneSensorCommandHandler = Future<void> Function(
  DashboardWidgetConfig config,
  Map<String, Object?> variables,
);

class PhoneSensorWidget extends ConsumerStatefulWidget {
  const PhoneSensorWidget({
    required this.config,
    required this.onCommand,
    this.enabled = true,
    super.key,
  });

  final DashboardWidgetConfig config;
  final PhoneSensorCommandHandler onCommand;
  final bool enabled;

  @override
  ConsumerState<PhoneSensorWidget> createState() => _PhoneSensorWidgetState();
}

class _PhoneSensorWidgetState extends ConsumerState<PhoneSensorWidget>
    with WidgetsBindingObserver, RouteAware {
  late final PhoneInputOutputService _service;
  StreamSubscription<PhoneSensorReading>? _sensorSubscription;
  Timer? _sendTimer;
  PhoneSensorReading? _reading;
  PhoneSensorReading? _pendingReading;
  ModalRoute<dynamic>? _route;
  String? _errorMessage;
  double _baselineX = 0;
  double _baselineY = 0;
  DateTime? _lastSentAt;
  bool _visible = false;
  bool _visibleBeforeRouteCover = false;
  bool _routeVisible = true;
  bool _appResumed = true;
  bool _listeningForVoice = false;
  bool _flashlightEnabled = false;
  bool _sentSensorCommand = false;
  bool _calibrated = false;

  PhoneSensorSource get _source =>
      PhoneSensorSource.fromName(widget.config.phoneSensorSource);

  @override
  void initState() {
    super.initState();
    _service = ref.read(phoneInputOutputServiceFactoryProvider)();
    _appResumed =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed ||
        WidgetsBinding.instance.lifecycleState == null;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextRoute = ModalRoute.of(context);
    if (identical(nextRoute, _route)) return;
    if (_route != null) appRouteObserver.unsubscribe(this);
    _route = nextRoute;
    if (nextRoute is ModalRoute<dynamic>) {
      appRouteObserver.subscribe(this, nextRoute);
      _routeVisible = nextRoute.isCurrent;
      _refreshSensorState();
    }
  }

  @override
  void didUpdateWidget(covariant PhoneSensorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.phoneSensorSource != widget.config.phoneSensorSource ||
        oldWidget.enabled != widget.enabled) {
      _reading = null;
      _baselineX = 0;
      _baselineY = 0;
      _calibrated = false;
      _errorMessage = null;
      _refreshSensorState();
    }
  }

  @override
  void didPush() {
    setState(() => _routeVisible = true);
    _refreshSensorState();
  }

  @override
  void didPopNext() {
    setState(() {
      _routeVisible = true;
      _visible = _visible || _visibleBeforeRouteCover;
    });
    _refreshSensorState();
  }

  @override
  void didPushNext() {
    _visibleBeforeRouteCover = _visible;
    setState(() => _routeVisible = false);
    _refreshSensorState();
  }

  @override
  void didPop() {
    setState(() => _routeVisible = false);
    _refreshSensorState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _appResumed = state == AppLifecycleState.resumed);
    _refreshSensorState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    _stopSensor();
    unawaited(_service.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VisibilityDetector(
    key: Key('phone-sensor-visibility-${widget.config.id}'),
    onVisibilityChanged: (info) => _setVisible(info.visibleFraction >= 0.05),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _sensorReadout()),
        if (_source == PhoneSensorSource.tilt)
          TextButton.icon(
            onPressed: _reading == null ? null : _calibrate,
            icon: const Icon(Icons.center_focus_strong),
            label: Text(_calibrated ? 'Recalibrate' : 'Calibrate neutral'),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 2,
          runSpacing: 0,
          children: [
            IconButton(
              tooltip: _listeningForVoice
                  ? 'Listening for a voice command'
                  : 'Voice command',
              onPressed:
                  _listeningForVoice || _source == PhoneSensorSource.microphone
                  ? null
                  : _listenForVoiceCommand,
              icon: _listeningForVoice
                  ? const Icon(Icons.hearing)
                  : const Icon(Icons.mic_none),
            ),
            IconButton(
              tooltip: _flashlightEnabled
                  ? 'Turn flashlight off'
                  : 'Turn flashlight on',
              onPressed: _toggleFlashlight,
              icon: Icon(
                _flashlightEnabled ? Icons.flashlight_on : Icons.flashlight_off,
              ),
            ),
            IconButton(
              tooltip: 'Vibrate',
              onPressed: _vibrate,
              icon: const Icon(Icons.vibration),
            ),
          ],
        ),
        if (!_sensorActive)
          Text(
            'Paused while this widget is not visible.',
            style: Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
        if (_errorMessage != null)
          Text(
            _errorMessage!,
            key: const Key('phone-sensor-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    ),
  );

  bool get _sensorActive => _sensorSubscription != null;
  bool get _phoneActionsAvailable =>
      widget.enabled && _visible && _routeVisible && _appResumed;

  Widget _sensorReadout() {
    final reading = _reading;
    if (reading == null) {
      return Center(
        child: Text(
          _source == PhoneSensorSource.location
              ? 'Waiting for GPS'
              : _source == PhoneSensorSource.microphone
              ? 'Waiting for microphone'
              : 'Waiting for tilt',
          textAlign: TextAlign.center,
        ),
      );
    }
    return switch (_source) {
      PhoneSensorSource.tilt => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'X  ${_format(_commandValues(reading)['x']!)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            'Y  ${_format(_commandValues(reading)['y']!)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            'Sensitivity ${widget.config.sensitivity.toStringAsFixed(1)}×',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
      PhoneSensorSource.location => Center(
        child: Text(
          'Lat ${reading.latitude?.toStringAsFixed(5) ?? '—'}\n'
          'Lon ${reading.longitude?.toStringAsFixed(5) ?? '—'}\n'
          '± ${reading.accuracy?.toStringAsFixed(0) ?? '—'} m',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      PhoneSensorSource.microphone => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Mic ${(reading.level * 100).round()}%'),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: reading.level),
        ],
      ),
    };
  }

  void _setVisible(bool visible) {
    if (_visible == visible) return;
    setState(() => _visible = visible);
    _refreshSensorState();
  }

  void _refreshSensorState() {
    if (!mounted) return;
    final shouldRun =
        widget.enabled && _visible && _routeVisible && _appResumed;
    if (shouldRun && _sensorSubscription == null) {
      _startSensor();
    } else if (!shouldRun && _sensorSubscription != null) {
      _stopSensor();
    }
  }

  void _startSensor() {
    setState(() {
      _errorMessage = null;
      _lastSentAt = null;
    });
    try {
      _sensorSubscription = _service
          .watchSensor(_source)
          .listen(
            (reading) {
              if (!mounted || !_sensorActive) return;
              setState(() => _reading = reading);
              if (widget.config.commandTemplate.trim().isNotEmpty &&
                  (_source != PhoneSensorSource.tilt || _calibrated)) {
                _pendingReading = reading;
                _sendLatestReading();
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!mounted) return;
              setState(() => _errorMessage = error.toString());
              _stopSensor(sendStop: true);
            },
          );
    } catch (error) {
      setState(() => _errorMessage = error.toString());
    }
  }

  void _sendLatestReading() {
    final reading = _pendingReading;
    if (reading == null) return;
    final interval = Duration(
      milliseconds: math.max(0, widget.config.rateLimitMs),
    );
    final now = DateTime.now();
    final lastSent = _lastSentAt;
    if (lastSent != null && now.difference(lastSent) < interval) {
      _sendTimer ??= Timer(interval - now.difference(lastSent), () {
        _sendTimer = null;
        _sendLatestReading();
      });
      return;
    }
    _pendingReading = null;
    _lastSentAt = now;
    _sentSensorCommand = true;
    unawaited(widget.onCommand(widget.config, _commandValues(reading)));
  }

  Map<String, Object?> _commandValues(PhoneSensorReading reading) =>
      phoneSensorCommandVariables(
        source: _source,
        reading: reading,
        baselineX: _baselineX,
        baselineY: _baselineY,
        deadZone: widget.config.deadZone,
        sensitivity: widget.config.sensitivity,
        invertX: widget.config.invertX,
        invertY: widget.config.invertY,
      );

  void _calibrate() {
    final reading = _reading;
    if (reading == null) return;
    setState(() {
      _baselineX = reading.x;
      _baselineY = reading.y;
      _calibrated = true;
    });
    _pendingReading = reading;
    _sendLatestReading();
  }

  void _stopSensor({bool sendStop = true}) {
    final subscription = _sensorSubscription;
    _sensorSubscription = null;
    _sendTimer?.cancel();
    _sendTimer = null;
    _pendingReading = null;
    if (subscription != null) unawaited(subscription.cancel());
    if (_listeningForVoice) {
      unawaited(_service.stopListeningForCommand());
      _listeningForVoice = false;
    }
    _calibrated = false;
    if (subscription != null && sendStop && _sentSensorCommand) {
      _sentSensorCommand = false;
      final stopTemplate = widget.config.stopCommandTemplate;
      if (stopTemplate.trim().isNotEmpty) {
        unawaited(
          widget.onCommand(
            widget.config.copyWith(
              commandTemplate: stopTemplate,
              commandFormat: 'template',
            ),
            const {'x': 0, 'y': 0, 'value': 0},
          ),
        );
      }
    }
    if (_flashlightEnabled) {
      unawaited(_setFlashlight(false, reportError: false));
    }
  }

  Future<void> _listenForVoiceCommand() async {
    if (!_phoneActionsAvailable) return;
    if (widget.config.voiceCommandMappings.isEmpty) {
      setState(
        () => _errorMessage =
            'Add phrase=command mappings in widget settings first.',
      );
      return;
    }
    setState(() {
      _listeningForVoice = true;
      _errorMessage = null;
    });
    try {
      final transcript = await _service.listenForCommand();
      if (!_phoneActionsAvailable) return;
      final normalized = _normalizePhrase(transcript);
      String? matchedTemplate;
      for (final entry in widget.config.voiceCommandMappings.entries) {
        if (_normalizePhrase(entry.key) == normalized) {
          matchedTemplate = entry.value;
          break;
        }
      }
      if (matchedTemplate == null) {
        throw StateError('No command mapping matched "$transcript".');
      }
      await widget.onCommand(
        widget.config.copyWith(
          commandTemplate: matchedTemplate,
          commandFormat: 'template',
        ),
        {'text': transcript, 'voice': transcript, 'value': transcript},
      );
      if (mounted) setState(() => _errorMessage = null);
    } catch (error) {
      if (mounted && _phoneActionsAvailable) {
        setState(() => _errorMessage = error.toString());
      }
    } finally {
      if (mounted) setState(() => _listeningForVoice = false);
    }
  }

  String _normalizePhrase(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Future<void> _toggleFlashlight() async {
    await _setFlashlight(!_flashlightEnabled);
  }

  Future<void> _setFlashlight(bool enabled, {bool reportError = true}) async {
    if (enabled && !_phoneActionsAvailable) return;
    try {
      await _service.setFlashlight(enabled);
      if (enabled && !_phoneActionsAvailable) {
        await _service.setFlashlight(false);
        return;
      }
      if (mounted) setState(() => _flashlightEnabled = enabled);
    } catch (error) {
      if (reportError && mounted) {
        setState(() => _errorMessage = error.toString());
      }
    }
  }

  Future<void> _vibrate() async {
    if (!_phoneActionsAvailable) return;
    try {
      await _service.vibrate();
      if (mounted) setState(() => _errorMessage = null);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    }
  }

  String _format(Object value) =>
      value is num ? value.toStringAsFixed(2) : value.toString();
}
