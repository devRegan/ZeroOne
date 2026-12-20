import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../projects/domain/models/dashboard_layout.dart';
import '../../phone_controls/presentation/phone_sensor_widget.dart';

typedef DashboardCommandHandler = Future<void> Function(
  DashboardWidgetConfig config,
  Map<String, Object?> variables,
);

class DashboardWidgetRenderer extends StatefulWidget {
  const DashboardWidgetRenderer({
    required this.config,
    required this.value,
    required this.log,
    required this.onCommand,
    this.sensorEnabled = true,
    this.hapticsEnabled = true,
    this.unitSystem = 'metric',
    this.editing = false,
    this.editLeading,
    this.editActions,
    super.key,
  });

  final DashboardWidgetConfig config;
  final Object? value;
  final List<String> log;
  final DashboardCommandHandler onCommand;
  final bool sensorEnabled;
  final bool hapticsEnabled;
  final String unitSystem;
  final bool editing;
  final Widget? editLeading;
  final Widget? editActions;

  @override
  State<DashboardWidgetRenderer> createState() =>
      _DashboardWidgetRendererState();
}

class _DashboardWidgetRendererState extends State<DashboardWidgetRenderer> {
  Timer? _rateTimer;
  Timer? _repeatTimer;
  Map<String, Object?>? _pendingVariables;
  bool _pressed = false;
  bool _toggleValue = false;
  bool _switchValue = false;
  String? _selectedOption;
  String _textValue = '';
  Color _selectedColor = const Color(0xff00bcd4);
  final List<double> _history = [];

  DashboardWidgetConfig get config => widget.config;

  @override
  void didUpdateWidget(covariant DashboardWidgetRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value is num) {
      _history.add((widget.value! as num).toDouble());
      if (_history.length > 30) _history.removeAt(0);
    }
  }

  @override
  void dispose() {
    _rateTimer?.cancel();
    _repeatTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(config.color);
    final title = config.label.isNotEmpty
        ? config.label
        : _titleFor(config.type);
    return Card(
      key: Key('dashboard-widget-${config.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (widget.editing && widget.editLeading != null) ...[
                  widget.editLeading!,
                  const SizedBox(width: 4),
                ] else ...[
                  Icon(_iconFor(config.icon), color: color, size: 20),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.editing && widget.editActions != null)
                  widget.editActions!,
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: IgnorePointer(
                ignoring: widget.editing,
                child: _buildContent(color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(Color color) {
    switch (config.type) {
      case 'button':
        return _buildButton(color);
      case 'switch':
        return _buildSwitch(color);
      case 'slider':
        return _buildSlider(color);
      case 'joystick':
        return _buildJoystick(color);
      case 'dpad':
        return _buildDpad(color);
      case 'text':
        return _buildTextCommand(color);
      case 'color':
        return _buildColorControl(color);
      case 'dropdown':
        return _buildDropdown(color);
      case 'value':
        return _buildValue();
      case 'gauge':
        return _buildGauge(color);
      case 'progress':
        return _buildProgress(color);
      case 'led':
        return _buildLed(color);
      case 'chart':
        return _buildChart(color);
      case 'log':
        return _buildLog();
      case 'phoneSensor':
        return PhoneSensorWidget(
          config: config,
          onCommand: widget.onCommand,
          enabled: widget.sensorEnabled,
        );
      default:
        return const Center(child: Text('Unsupported widget type'));
    }
  }

  Widget _buildButton(Color color) {
    final isToggle = !config.momentary;
    return Center(
      child: GestureDetector(
        onTap: isToggle
            ? () {
                _toggleValue = !_toggleValue;
                _feedback();
                _send({'value': _toggleValue ? 1 : 0});
                setState(() {});
              }
            : null,
        onTapDown: isToggle ? null : (_) => _pressButton(),
        onTapUp: isToggle ? null : (_) => _releaseButton(),
        onTapCancel: isToggle ? null : _releaseButton,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: double.infinity,
          height: 64,
          decoration: BoxDecoration(
            color: (_pressed || (isToggle && _toggleValue))
                ? color
                : color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color),
          ),
          alignment: Alignment.center,
          child: Text(
            isToggle
                ? (_toggleValue ? 'ON' : 'OFF')
                : (_pressed ? 'Pressed' : 'Press and hold'),
            style: TextStyle(
              color: (_pressed || (isToggle && _toggleValue))
                  ? Colors.white
                  : color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _pressButton() {
    if (_pressed) return;
    _pressed = true;
    _feedback();
    _send({'value': 1});
    _repeatTimer?.cancel();
    if (config.repeatIntervalMs > 0) {
      _repeatTimer = Timer.periodic(
        Duration(milliseconds: config.repeatIntervalMs),
        (_) => _send({'value': 1}),
      );
    }
    setState(() {});
  }

  void _releaseButton() {
    if (!_pressed) return;
    _pressed = false;
    _repeatTimer?.cancel();
    _repeatTimer = null;
    _sendTemplate(config.releaseCommandTemplate, {'value': 0});
    _sendTemplate(config.stopCommandTemplate, {'value': 0});
    setState(() {});
  }

  Widget _buildSwitch(Color color) => Center(
    child: Switch.adaptive(
      value: _switchValue,
      activeTrackColor: color,
      onChanged: (value) async {
        if (config.confirmBeforeCommand) {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Confirm safety action'),
              content: const Text(
                'Check the hardware and surrounding area before changing '
                'this safety-critical control.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirm'),
                ),
              ],
            ),
          );
          if (confirmed != true || !mounted) return;
        }
        setState(() => _switchValue = value);
        _feedback();
        _send({'value': value ? 1 : 0});
      },
    ),
  );

  Widget _buildSlider(Color color) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        _formatNumber(_safeSliderValue),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Slider(
        value: _safeSliderValue,
        min: _safeSliderMin,
        max: _safeSliderMax,
        divisions: _sliderDivisions,
        activeColor: color,
        onChanged: (value) {
          setState(() => _sliderValue = value);
          _rateLimitedSend({'value': value});
        },
        onChangeEnd: (value) => _send({'value': value}),
      ),
    ],
  );

  double? _sliderValue;

  bool get _hasValidSliderRange {
    final minimum = config.minValue;
    final maximum = config.maxValue;
    return minimum.isFinite &&
        maximum.isFinite &&
        maximum > minimum &&
        (maximum - minimum).isFinite;
  }

  double get _safeSliderMin => _hasValidSliderRange ? config.minValue : 0;

  double get _safeSliderMax => _hasValidSliderRange ? config.maxValue : 1;

  double get _safeSliderValue {
    final value = _sliderValue ?? config.initialValue;
    if (!value.isFinite) return _safeSliderMin;
    return value.clamp(_safeSliderMin, _safeSliderMax).toDouble();
  }

  int? get _sliderDivisions {
    if (!config.step.isFinite || config.step <= 0) return null;
    final count = ((_safeSliderMax - _safeSliderMin) / config.step).round();
    return count > 0 && count <= 1000 ? count : null;
  }

  Widget _buildJoystick(Color color) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.min(constraints.maxWidth, constraints.maxHeight);
      return Center(
        child: SizedBox(
          width: side,
          height: side,
          child: LayoutBuilder(
            builder: (context, inner) {
              return GestureDetector(
                onPanUpdate: (details) {
                  final x = (details.localPosition.dx / inner.maxWidth * 2 - 1)
                      .clamp(-1.0, 1.0);
                  final y = (1 - details.localPosition.dy / inner.maxHeight * 2)
                      .clamp(-1.0, 1.0);
                  final magnitude = math.sqrt(x * x + y * y);
                  if (magnitude < config.deadZone) {
                    _rateLimitedSend({'x': 0.0, 'y': 0.0});
                    return;
                  }
                  final scale =
                      (magnitude - config.deadZone) /
                      (magnitude * (1 - config.deadZone));
                  _rateLimitedSend({
                    'x': (x * scale).clamp(-1.0, 1.0),
                    'y': (y * scale).clamp(-1.0, 1.0),
                  });
                },
                onPanEnd: (_) => _stopJoystick(),
                onPanCancel: _stopJoystick,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.12),
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Center(
                    child: Container(
                      width: side * 0.25,
                      height: side * 0.25,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                      ),
                      child: const Icon(Icons.gamepad, color: Colors.white),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );

  void _stopJoystick() {
    _sendTemplate(config.stopCommandTemplate, {'x': 0, 'y': 0});
    _rateLimitedSend({'x': 0, 'y': 0});
  }

  Widget _buildDpad(Color color) {
    Widget direction(String symbol, String value, {double size = 48}) =>
        Semantics(
          button: true,
          label: value,
          child: Tooltip(
            message: value,
            child: Material(
              color: color.withValues(alpha: 0.12),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  _feedback();
                  _send({'direction': value, 'value': value});
                },
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Center(
                    child: Text(
                      symbol,
                      style: TextStyle(color: color, fontSize: 22),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 160 || constraints.maxHeight < 152;
        if (compact) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    direction('←', 'left', size: 44),
                    direction('↑', 'up', size: 44),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    direction('↓', 'down', size: 44),
                    direction('→', 'right', size: 44),
                  ],
                ),
              ],
            ),
          );
        }

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              direction('↑', 'up'),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  direction('←', 'left'),
                  const SizedBox(width: 16),
                  direction('→', 'right'),
                ],
              ),
              direction('↓', 'down'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTextCommand(Color color) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxHeight < 120;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Enter command',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => _textValue = value,
            onSubmitted: (value) {
              _textValue = value;
              _send({'text': value, 'value': value});
            },
          ),
          SizedBox(height: compact ? 4 : 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: () => _send({'text': _textValue, 'value': _textValue}),
              icon: const Icon(Icons.send),
              label: const Text('Send'),
              style: FilledButton.styleFrom(
                foregroundColor: color,
                minimumSize: Size(0, compact ? 44 : 48),
                tapTargetSize: compact
                    ? MaterialTapTargetSize.shrinkWrap
                    : null,
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _buildColorControl(Color color) => Center(
    child: OutlinedButton.icon(
      onPressed: () async {
        final chosen = await showDialog<Color>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Choose color'),
            content: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in _colorOptions)
                  InkWell(
                    onTap: () => Navigator.pop(context, option),
                    child: CircleAvatar(backgroundColor: option, radius: 20),
                  ),
              ],
            ),
          ),
        );
        if (chosen == null) return;
        setState(() => _selectedColor = chosen);
        _send({
          'value': '#${chosen.toARGB32().toRadixString(16).substring(2)}',
        });
      },
      icon: Icon(Icons.palette_outlined, color: _selectedColor),
      label: const Text('Pick color'),
      style: OutlinedButton.styleFrom(foregroundColor: color),
    ),
  );

  Widget _buildDropdown(Color color) {
    final options = config.options.isEmpty
        ? const ['manual', 'auto', 'off']
        : config.options;
    final selected = options.contains(_selectedOption) ? _selectedOption : null;
    return Center(
      child: DropdownButton<String>(
        isExpanded: true,
        value: selected,
        hint: const Text('Select mode'),
        items: [
          for (final option in options)
            DropdownMenuItem(
              value: option,
              child: Text(option, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) {
          if (value == null) return;
          setState(() => _selectedOption = value);
          _send({'value': value});
        },
        style: TextStyle(color: color),
      ),
    );
  }

  Widget _buildValue() => Center(
    child: Text(
      '${_displayValue()}${widget.value == null ? '' : ' $_displayUnit'}',
      style: Theme.of(context).textTheme.headlineMedium,
    ),
  );

  Widget _buildGauge(Color color) {
    final value = _numericValue;
    final ratio = value == null
        ? 0.0
        : ((value - config.minValue) / _range).clamp(0.0, 1.0);
    return Center(
      child: SizedBox(
        width: 120,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: ratio,
                strokeWidth: 10,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
            Text(
              '${_displayValue()}${_displayUnit.isEmpty ? '' : '\n$_displayUnit'}',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(Color color) {
    final value = _numericValue;
    final ratio = value == null
        ? 0.0
        : ((value - config.minValue) / _range).clamp(0.0, 1.0);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${_displayValue()} $_displayUnit'),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: ratio,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
          ),
        ],
      ),
    );
  }

  Widget _buildLed(Color color) {
    final active =
        widget.value == true ||
        (widget.value is num && (widget.value! as num) != 0) ||
        widget.value?.toString().toLowerCase() == 'on';
    return Center(
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? color : Colors.grey.shade700,
          boxShadow: active
              ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 16)]
              : null,
        ),
      ),
    );
  }

  Widget _buildChart(Color color) {
    if (_history.isEmpty) return const Center(child: Text('Waiting for data'));
    final minValue = _history.reduce(math.min);
    final maxValue = _history.reduce(math.max);
    final span = math.max(maxValue - minValue, 1.0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final value in _history)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: FractionallySizedBox(
                heightFactor: ((value - minValue) / span).clamp(0.08, 1.0),
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLog() => ListView(
    children: [
      if (widget.log.isEmpty)
        const Text('Waiting for incoming data')
      else
        for (final line in widget.log.reversed.take(8))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(line, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
    ],
  );

  num? get _numericValue {
    final value = widget.value;
    return value is num ? value : num.tryParse(value?.toString() ?? '');
  }

  double get _range => config.maxValue <= config.minValue
      ? 1
      : config.maxValue - config.minValue;

  String _displayValue() {
    final value = widget.value;
    if (value == null) return '—';
    if (value is num) return _formatNumber(_convertValue(value));
    return value.toString();
  }

  String get _displayUnit {
    if (widget.unitSystem != 'imperial') return config.unit;
    return switch (config.unit.trim().toLowerCase()) {
      'c' || '°c' => '°F',
      'm' => 'ft',
      'km' => 'mi',
      'cm' || 'mm' => 'in',
      'km/h' => 'mph',
      _ => config.unit,
    };
  }

  double _convertValue(num value) {
    if (widget.unitSystem != 'imperial') return value.toDouble();
    final number = value.toDouble();
    return switch (config.unit.trim().toLowerCase()) {
      'c' || '°c' => number * 9 / 5 + 32,
      'm' => number * 3.28084,
      'km' => number * 0.621371,
      'cm' => number * 0.393701,
      'mm' => number * 0.0393701,
      'km/h' => number * 0.621371,
      _ => number,
    };
  }

  String _formatNumber(num value) =>
      value.toStringAsFixed(value % 1 == 0 ? 0 : 1);

  void _send(Map<String, Object?> variables) {
    _sendTemplate(config.commandTemplate, variables);
  }

  void _sendTemplate(String template, Map<String, Object?> variables) {
    if (template.trim().isEmpty) return;
    unawaited(
      widget.onCommand(config.copyWith(commandTemplate: template), variables),
    );
  }

  void _rateLimitedSend(Map<String, Object?> variables) {
    _pendingVariables = variables;
    if (_rateTimer != null) return;
    _sendPending();
    final limit = Duration(milliseconds: math.max(0, config.rateLimitMs));
    if (limit > Duration.zero) {
      _rateTimer = Timer(limit, () {
        _rateTimer = null;
        if (_pendingVariables != null) _rateLimitedSend(_pendingVariables!);
      });
    }
  }

  void _sendPending() {
    final pending = _pendingVariables;
    _pendingVariables = null;
    if (pending != null) _send(pending);
  }

  void _feedback() {
    if (config.hapticsEnabled && widget.hapticsEnabled) {
      unawaited(HapticFeedback.selectionClick());
    }
    if (config.soundEnabled) unawaited(SystemSound.play(SystemSoundType.click));
  }

  static const _colorOptions = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.white,
  ];

  static String _titleFor(String type) => switch (type) {
    'button' => 'Button',
    'switch' => 'Switch',
    'slider' => 'Slider',
    'joystick' => 'Joystick',
    'dpad' => 'D-Pad',
    'text' => 'Command',
    'color' => 'Color',
    'dropdown' => 'Mode',
    'value' => 'Value',
    'gauge' => 'Gauge',
    'progress' => 'Progress',
    'led' => 'LED',
    'chart' => 'Chart',
    'log' => 'Log',
    'phoneSensor' => 'Phone Sensor',
    _ => type,
  };

  static IconData _iconFor(String name) => switch (name) {
    'light' => Icons.lightbulb_outline,
    'power' => Icons.power_settings_new,
    'speed' => Icons.speed,
    'gamepad' => Icons.gamepad,
    'thermostat' => Icons.thermostat,
    'show_chart' => Icons.show_chart,
    'terminal' => Icons.terminal,
    'palette' => Icons.palette_outlined,
    'toggle' => Icons.toggle_on_outlined,
    _ => Icons.tune,
  };
}
