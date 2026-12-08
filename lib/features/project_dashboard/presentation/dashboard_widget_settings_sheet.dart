import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_header.dart';
import '../../projects/domain/models/dashboard_layout.dart';
import '../../phone_controls/domain/phone_sensor.dart';
import 'dashboard_widget_renderer.dart';

class DashboardWidgetSettingsSheet extends StatefulWidget {
  const DashboardWidgetSettingsSheet({
    required this.config,
    required this.value,
    super.key,
  });

  final DashboardWidgetConfig config;
  final Object? value;

  @override
  State<DashboardWidgetSettingsSheet> createState() =>
      _DashboardWidgetSettingsSheetState();
}

class _DashboardWidgetSettingsSheetState
    extends State<DashboardWidgetSettingsSheet> {
  late DashboardWidgetConfig _draft = widget.config;
  final Map<String, TextEditingController> _controllers = {};
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final values = <String, String>{
      'label': _draft.label,
      'icon': _draft.icon,
      'dataBinding': _draft.dataBinding,
      'unit': _draft.unit,
      'commandTemplate': _draft.commandTemplate,
      'releaseCommandTemplate': _draft.releaseCommandTemplate,
      'stopCommandTemplate': _draft.stopCommandTemplate,
      'x': _draft.x.toString(),
      'y': _draft.y.toString(),
      'width': _draft.width.toString(),
      'height': _draft.height.toString(),
      'minValue': _draft.minValue.toString(),
      'maxValue': _draft.maxValue.toString(),
      'step': _draft.step.toString(),
      'deadZone': _draft.deadZone.toString(),
      'sensitivity': _draft.sensitivity.toString(),
      'voiceCommandMappings': _draft.voiceCommandMappings.entries
          .map((entry) => '${entry.key}=${entry.value}')
          .join('\n'),
      'rateLimitMs': _draft.rateLimitMs.toString(),
      'repeatIntervalMs': _draft.repeatIntervalMs.toString(),
      'options': _draft.options.join(', '),
    };
    for (final entry in values.entries) {
      _controllers[entry.key] = TextEditingController(text: entry.value);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.only(
        left: 20,
        top: 16,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: FractionallySizedBox(
        heightFactor: 0.94,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Widget settings',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close settings',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                children: [
                  const SectionHeader(title: 'Preview'),
                  SizedBox(
                    height: 220,
                    child: DashboardWidgetRenderer(
                      config: _draft,
                      value: widget.value,
                      log: const [],
                      onCommand: (_, _) async {},
                      sensorEnabled: false,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const SectionHeader(title: 'Appearance and binding'),
                  DropdownButtonFormField<String>(
                    key: ValueKey('widget-type-${_draft.type}'),
                    initialValue: _draft.type,
                    decoration: const InputDecoration(labelText: 'Widget type'),
                    items: [
                      for (final type in _widgetTypes)
                        DropdownMenuItem(value: type, child: Text(type)),
                    ],
                    onChanged: (type) {
                      if (type != null) {
                        setState(() => _draft = _draft.copyWith(type: type));
                      }
                    },
                  ),
                  _field('Label', 'label'),
                  _field('Icon name', 'icon'),
                  _field('Data binding name', 'dataBinding'),
                  _field('Display unit', 'unit'),
                  _field('Options (comma separated)', 'options'),
                  if (_draft.type == 'phoneSensor') ...[
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        'phone-sensor-source-${_draft.phoneSensorSource}',
                      ),
                      initialValue: _draft.phoneSensorSource,
                      decoration: const InputDecoration(
                        labelText: 'Phone sensor input',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'tilt',
                          child: Text('Tilt (accelerometer + gyroscope)'),
                        ),
                        DropdownMenuItem(
                          value: 'location',
                          child: Text('GPS location'),
                        ),
                        DropdownMenuItem(
                          value: 'microphone',
                          child: Text('Microphone level'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          final currentSource = PhoneSensorSource.fromName(
                            _draft.phoneSensorSource,
                          );
                          final nextSource = PhoneSensorSource.fromName(value);
                          setState(
                            () => _draft = _draft.copyWith(
                              phoneSensorSource: value,
                              commandTemplate:
                                  _draft.commandTemplate ==
                                      currentSource.defaultCommandTemplate
                                  ? nextSource.defaultCommandTemplate
                                  : _draft.commandTemplate,
                            ),
                          );
                        }
                      },
                    ),
                    _field('Sensitivity (0.1–5)', 'sensitivity', numeric: true),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Invert X axis'),
                      value: _draft.invertX,
                      onChanged: (value) => setState(
                        () => _draft = _draft.copyWith(invertX: value),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Invert Y axis'),
                      value: _draft.invertY,
                      onChanged: (value) => setState(
                        () => _draft = _draft.copyWith(invertY: value),
                      ),
                    ),
                    _field(
                      'Voice commands (phrase=template, one per line)',
                      'voiceCommandMappings',
                      maxLines: 5,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text('Color', style: Theme.of(context).textTheme.titleSmall),
                  Wrap(
                    spacing: 10,
                    children: [
                      for (final color in _colors)
                        InkWell(
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              color: color.toARGB32(),
                            ),
                          ),
                          child: CircleAvatar(
                            backgroundColor: color,
                            radius: 16,
                            child: color.toARGB32() == _draft.color
                                ? const Icon(Icons.check, size: 16)
                                : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SectionHeader(title: 'Commands'),
                  DropdownButtonFormField<String>(
                    key: ValueKey('command-format-${_draft.commandFormat}'),
                    initialValue: _draft.commandFormat,
                    decoration: const InputDecoration(
                      labelText: 'Command format',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'template',
                        child: Text('Template'),
                      ),
                      DropdownMenuItem(
                        value: 'plainText',
                        child: Text('Plain text'),
                      ),
                      DropdownMenuItem(value: 'json', child: Text('JSON')),
                      DropdownMenuItem(
                        value: 'binary',
                        child: Text('Binary frame'),
                      ),
                    ],
                    onChanged: (format) {
                      if (format != null) {
                        setState(
                          () => _draft = _draft.copyWith(commandFormat: format),
                        );
                      }
                    },
                  ),
                  _field('Command template', 'commandTemplate', maxLines: 2),
                  if (_draft.type == 'phoneSensor')
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Tilt uses {x}, {y}, and {value}; GPS uses '
                        '{latitude}, {longitude}, {altitude}, and {accuracy}; '
                        'microphone level uses {value}.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  _field(
                    'Release command template',
                    'releaseCommandTemplate',
                    maxLines: 2,
                  ),
                  _field(
                    'Stop command template',
                    'stopCommandTemplate',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  const SectionHeader(title: 'Position, size, and range'),
                  Row(
                    children: [
                      Expanded(child: _field('Grid X', 'x', numeric: true)),
                      const SizedBox(width: 8),
                      Expanded(child: _field('Grid Y', 'y', numeric: true)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _field('Width', 'width', numeric: true)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field('Height', 'height', numeric: true),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _field('Minimum', 'minValue', numeric: true),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field('Maximum', 'maxValue', numeric: true),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: _field('Step', 'step', numeric: true)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _field('Dead zone', 'deadZone', numeric: true),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field(
                          'Rate limit (ms)',
                          'rateLimitMs',
                          numeric: true,
                        ),
                      ),
                    ],
                  ),
                  _field(
                    'Hold repeat interval (ms)',
                    'repeatIntervalMs',
                    numeric: true,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Momentary button (off = toggle)'),
                    value: _draft.momentary,
                    onChanged: (value) => setState(
                      () => _draft = _draft.copyWith(momentary: value),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Haptic feedback'),
                    value: _draft.hapticsEnabled,
                    onChanged: (value) => setState(
                      () => _draft = _draft.copyWith(hapticsEnabled: value),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Sound feedback'),
                    value: _draft.soundEnabled,
                    onChanged: (value) => setState(
                      () => _draft = _draft.copyWith(soundEnabled: value),
                    ),
                  ),
                ],
              ),
            ),
            if (_validationError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _validationError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save widget'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _field(
    String label,
    String key, {
    bool numeric = false,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextField(
      controller: _controllers[key],
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (value) {
        setState(() {
          _validationError = null;
          switch (key) {
            case 'label':
              _draft = _draft.copyWith(label: value);
            case 'icon':
              _draft = _draft.copyWith(icon: value);
            case 'dataBinding':
              _draft = _draft.copyWith(dataBinding: value);
            case 'unit':
              _draft = _draft.copyWith(unit: value);
            case 'commandTemplate':
              _draft = _draft.copyWith(commandTemplate: value);
            case 'releaseCommandTemplate':
              _draft = _draft.copyWith(releaseCommandTemplate: value);
            case 'stopCommandTemplate':
              _draft = _draft.copyWith(stopCommandTemplate: value);
            case 'x':
              _draft = _draft.copyWith(x: int.tryParse(value) ?? _draft.x);
            case 'y':
              _draft = _draft.copyWith(y: int.tryParse(value) ?? _draft.y);
            case 'width':
              _draft = _draft.copyWith(
                width: int.tryParse(value) ?? _draft.width,
              );
            case 'height':
              _draft = _draft.copyWith(
                height: int.tryParse(value) ?? _draft.height,
              );
            case 'minValue':
              _draft = _draft.copyWith(
                minValue: double.tryParse(value) ?? _draft.minValue,
              );
            case 'maxValue':
              _draft = _draft.copyWith(
                maxValue: double.tryParse(value) ?? _draft.maxValue,
              );
            case 'step':
              _draft = _draft.copyWith(
                step: double.tryParse(value) ?? _draft.step,
              );
            case 'deadZone':
              _draft = _draft.copyWith(
                deadZone: double.tryParse(value) ?? _draft.deadZone,
              );
            case 'sensitivity':
              _draft = _draft.copyWith(
                sensitivity: double.tryParse(value) ?? _draft.sensitivity,
              );
            case 'rateLimitMs':
              _draft = _draft.copyWith(
                rateLimitMs: int.tryParse(value) ?? _draft.rateLimitMs,
              );
            case 'repeatIntervalMs':
              _draft = _draft.copyWith(
                repeatIntervalMs:
                    int.tryParse(value) ?? _draft.repeatIntervalMs,
              );
            case 'options':
              _draft = _draft.copyWith(
                options: value
                    .split(',')
                    .map((option) => option.trim())
                    .where((option) => option.isNotEmpty)
                    .toList(),
              );
            case 'voiceCommandMappings':
              _draft = _draft.copyWith(
                voiceCommandMappings: _parseVoiceCommandMappings(value),
              );
          }
        });
      },
    ),
  );

  void _save() {
    final error = _validateDraft();
    if (error != null) {
      setState(() => _validationError = error);
      return;
    }
    Navigator.pop(context, _draft);
  }

  String? _validateDraft() {
    const integerFields = [
      'x',
      'y',
      'width',
      'height',
      'rateLimitMs',
      'repeatIntervalMs',
    ];
    if (integerFields.any(
      (key) => int.tryParse(_controllers[key]!.text) == null,
    )) {
      return 'Position, size, and timing fields must be whole numbers.';
    }
    const decimalFields = [
      'minValue',
      'maxValue',
      'step',
      'deadZone',
      'sensitivity',
    ];
    if (decimalFields.any(
      (key) => double.tryParse(_controllers[key]!.text) == null,
    )) {
      return 'Range and joystick settings must be valid numbers.';
    }
    if (_draft.x < 0 ||
        _draft.x > 5 ||
        _draft.y < 0 ||
        _draft.y > 40 ||
        _draft.width < 1 ||
        _draft.width > 6 - _draft.x ||
        _draft.height < 1 ||
        _draft.height > 4) {
      return 'Position and size must fit the dashboard grid.';
    }
    if (!_draft.minValue.isFinite || !_draft.maxValue.isFinite) {
      return 'Minimum and maximum values must be finite numbers.';
    }
    if (const {'slider', 'gauge', 'progress'}.contains(_draft.type) &&
        _draft.maxValue <= _draft.minValue) {
      return 'Maximum must be greater than minimum.';
    }
    if (!_draft.step.isFinite ||
        (_draft.type == 'slider' && _draft.step <= 0)) {
      return 'Slider step must be a positive finite number.';
    }
    if (!_draft.deadZone.isFinite ||
        (const {'joystick', 'phoneSensor'}.contains(_draft.type) &&
            (_draft.deadZone < 0 || _draft.deadZone >= 1))) {
      return 'Dead zone must be at least 0 and less than 1.';
    }
    if (_draft.type == 'phoneSensor' &&
        (!_draft.sensitivity.isFinite ||
            _draft.sensitivity < 0.1 ||
            _draft.sensitivity > 5)) {
      return 'Phone sensor sensitivity must be between 0.1 and 5.';
    }
    if (_draft.type == 'phoneSensor' &&
        _draft.phoneSensorSource == 'tilt' &&
        _draft.stopCommandTemplate.trim().isEmpty) {
      return 'Tilt steering needs a stop command for when the widget pauses.';
    }
    if (_draft.rateLimitMs < 0 || _draft.repeatIntervalMs < 0) {
      return 'Rate limits and repeat intervals cannot be negative.';
    }
    return null;
  }

  Map<String, String> _parseVoiceCommandMappings(String value) {
    final mappings = <String, String>{};
    for (final line in value.split('\n')) {
      final separator = line.indexOf('=');
      if (separator <= 0 || separator == line.length - 1) continue;
      final phrase = line.substring(0, separator).trim();
      final template = line.substring(separator + 1).trim();
      if (phrase.isNotEmpty && template.isNotEmpty) {
        mappings[phrase] = template;
      }
    }
    return mappings;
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

  static const _colors = [
    Colors.cyan,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.red,
    Colors.purple,
    Colors.white,
  ];
}
