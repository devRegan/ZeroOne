import 'package:material_ui/material_ui.dart';

import '../../projects/domain/models/connection_profile.dart';
import '../../projects/domain/models/connection_type.dart';
import '../../projects/domain/models/usb_serial_settings.dart';

class ConnectionProfileEditor extends StatefulWidget {
  const ConnectionProfileEditor({this.initialProfile, super.key});

  final ConnectionProfile? initialProfile;

  @override
  State<ConnectionProfileEditor> createState() =>
      _ConnectionProfileEditorState();
}

class _ConnectionProfileEditorState extends State<ConnectionProfileEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  late final TextEditingController _deviceIdController;
  late final TextEditingController _portController;
  late final TextEditingController _localPortController;
  late final TextEditingController _baudRateController;
  late final TextEditingController _httpPollPathController;
  late final TextEditingController _pollIntervalController;
  late final TextEditingController _mqttPublishTopicController;
  late final TextEditingController _mqttSubscribeTopicController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late ConnectionType _type;
  late String _httpMethod;
  late int _mqttQos;
  late bool _autoReconnect;
  late int _usbDataBits;
  late UsbSerialParity _usbParity;
  late UsbSerialStopBits _usbStopBits;
  late bool _usbDtr;
  late bool _usbRts;
  late bool _autoConnectOnAttach;

  @override
  void initState() {
    super.initState();
    final profile = widget.initialProfile;
    _addressController = TextEditingController(text: profile?.address ?? '');
    _deviceIdController = TextEditingController(text: profile?.deviceId ?? '');
    _portController = TextEditingController(
      text: profile?.port?.toString() ?? '',
    );
    _localPortController = TextEditingController(
      text: profile?.localPort?.toString() ?? '',
    );
    _baudRateController = TextEditingController(
      text: profile?.baudRate?.toString() ?? '',
    );
    _httpPollPathController = TextEditingController(
      text: profile?.httpPollPath ?? '',
    );
    _pollIntervalController = TextEditingController(
      text: profile?.pollIntervalSeconds.toString() ?? '0',
    );
    _mqttPublishTopicController = TextEditingController(
      text: profile?.mqttPublishTopic ?? '',
    );
    _mqttSubscribeTopicController = TextEditingController(
      text: profile?.mqttSubscribeTopic ?? '',
    );
    _usbDataBits = profile?.usbDataBits ?? 8;
    _usbParity = profile?.usbParity ?? UsbSerialParity.none;
    _usbStopBits = profile?.usbStopBits ?? UsbSerialStopBits.one;
    _usbDtr = profile?.usbDtr ?? true;
    _usbRts = profile?.usbRts ?? false;
    _autoConnectOnAttach = profile?.autoConnectOnAttach ?? false;
    _usernameController = TextEditingController(
      text: profile?.credentials['username'] ?? '',
    );
    _passwordController = TextEditingController(
      text: profile?.credentials['password'] ?? '',
    );
    _type = profile?.type ?? ConnectionType.mock;
    _httpMethod = profile?.httpMethod ?? 'GET';
    _mqttQos = profile?.mqttQos ?? 0;
    _autoReconnect = profile?.autoReconnect ?? true;
  }

  @override
  void dispose() {
    _addressController.dispose();
    _deviceIdController.dispose();
    _portController.dispose();
    _localPortController.dispose();
    _baudRateController.dispose();
    _httpPollPathController.dispose();
    _pollIntervalController.dispose();
    _mqttPublishTopicController.dispose();
    _mqttSubscribeTopicController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final previous = widget.initialProfile;
    final credentials = previous?.type == _type
        ? Map<String, String>.from(previous!.credentials)
        : <String, String>{};
    _setCredential(credentials, 'username', _usernameController.text);
    _setCredential(credentials, 'password', _passwordController.text);
    Navigator.of(context).pop(
      ConnectionProfile(
        type: _type,
        address: _optionalText(_addressController.text),
        deviceId: _optionalText(_deviceIdController.text),
        port: _optionalInt(_portController.text),
        localPort: _optionalInt(_localPortController.text),
        baudRate: _optionalInt(_baudRateController.text),
        usbVendorId: previous?.type == _type ? previous!.usbVendorId : null,
        usbProductId: previous?.type == _type ? previous!.usbProductId : null,
        usbSerialNumber: previous?.type == _type
            ? previous!.usbSerialNumber
            : null,
        usbPortIndex: previous?.type == _type ? previous!.usbPortIndex : 0,
        usbDataBits: _usbDataBits,
        usbParity: _usbParity,
        usbStopBits: _usbStopBits,
        usbDtr: _usbDtr,
        usbRts: _usbRts,
        autoConnectOnAttach: _autoConnectOnAttach,
        credentials: credentials,
        serviceUuid: previous?.type == _type ? previous!.serviceUuid : null,
        writeCharacteristicUuid: previous?.type == _type
            ? previous!.writeCharacteristicUuid
            : null,
        notifyCharacteristicUuid: previous?.type == _type
            ? previous!.notifyCharacteristicUuid
            : null,
        writeWithResponse: previous?.type == _type
            ? previous!.writeWithResponse
            : true,
        httpMethod: _httpMethod,
        httpPollPath: _optionalText(_httpPollPathController.text),
        pollIntervalSeconds: _optionalInt(_pollIntervalController.text) ?? 0,
        mqttPublishTopic: _optionalText(_mqttPublishTopicController.text),
        mqttSubscribeTopic: _optionalText(_mqttSubscribeTopicController.text),
        mqttQos: _mqttQos,
        autoReconnect: _autoReconnect,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initialProfile == null
            ? 'Add connection profile'
            : 'Edit connection profile',
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                DropdownButtonFormField<ConnectionType>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Connection'),
                  items: [
                    for (final type in ConnectionType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(
                          type.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (type) {
                    if (type != null) {
                      setState(() => _type = type);
                    }
                  },
                ),
                if (_type != ConnectionType.usbSerial) ...[
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Host, IP address, or URL',
                      hintText: 'e.g. 192.168.4.1 or esp32.local',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  TextFormField(
                    controller: _deviceIdController,
                    decoration: const InputDecoration(
                      labelText: 'Device ID (optional)',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  TextFormField(
                    controller: _portController,
                    decoration: const InputDecoration(
                      labelText: 'Remote port (optional)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => _validateNumber(
                      value,
                      minimum: 1,
                      maximum: 65535,
                      label: 'Port',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                ],
                if (_type == ConnectionType.wifiUdp)
                  TextFormField(
                    controller: _localPortController,
                    decoration: const InputDecoration(
                      labelText: 'UDP listen port (0 = automatic)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => _validateNumber(
                      value,
                      minimum: 0,
                      maximum: 65535,
                      label: 'UDP listen port',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                if (_type == ConnectionType.usbSerial) ...[
                  TextFormField(
                    controller: _baudRateController,
                    decoration: const InputDecoration(
                      labelText: 'Baud rate',
                      hintText: '9600',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        _validateNumber(value, minimum: 1, label: 'Baud rate'),
                    textInputAction: TextInputAction.next,
                  ),
                  DropdownButtonFormField<int>(
                    initialValue: _usbDataBits,
                    decoration: const InputDecoration(labelText: 'Data bits'),
                    items: const [
                      DropdownMenuItem(value: 5, child: Text('5')),
                      DropdownMenuItem(value: 6, child: Text('6')),
                      DropdownMenuItem(value: 7, child: Text('7')),
                      DropdownMenuItem(value: 8, child: Text('8')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _usbDataBits = value);
                      }
                    },
                  ),
                  DropdownButtonFormField<UsbSerialParity>(
                    initialValue: _usbParity,
                    decoration: const InputDecoration(labelText: 'Parity'),
                    items: const [
                      DropdownMenuItem(
                        value: UsbSerialParity.none,
                        child: Text('None'),
                      ),
                      DropdownMenuItem(
                        value: UsbSerialParity.odd,
                        child: Text('Odd'),
                      ),
                      DropdownMenuItem(
                        value: UsbSerialParity.even,
                        child: Text('Even'),
                      ),
                      DropdownMenuItem(
                        value: UsbSerialParity.mark,
                        child: Text('Mark'),
                      ),
                      DropdownMenuItem(
                        value: UsbSerialParity.space,
                        child: Text('Space'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _usbParity = value);
                      }
                    },
                  ),
                  DropdownButtonFormField<UsbSerialStopBits>(
                    initialValue: _usbStopBits,
                    decoration: const InputDecoration(labelText: 'Stop bits'),
                    items: const [
                      DropdownMenuItem(
                        value: UsbSerialStopBits.one,
                        child: Text('1'),
                      ),
                      DropdownMenuItem(
                        value: UsbSerialStopBits.onePointFive,
                        child: Text('1.5'),
                      ),
                      DropdownMenuItem(
                        value: UsbSerialStopBits.two,
                        child: Text('2'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _usbStopBits = value);
                      }
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('DTR on open'),
                    subtitle: const Text(
                      'Often resets Arduino Uno/Nano boards.',
                    ),
                    value: _usbDtr,
                    onChanged: (value) => setState(() => _usbDtr = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('RTS on open'),
                    value: _usbRts,
                    onChanged: (value) => setState(() => _usbRts = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Connect when this device is plugged in'),
                    subtitle: const Text(
                      'Android may open ZeroOne for a matching USB device.',
                    ),
                    value: _autoConnectOnAttach,
                    onChanged: (value) =>
                        setState(() => _autoConnectOnAttach = value),
                  ),
                ],
                if (_type == ConnectionType.http) ...[
                  DropdownButtonFormField<String>(
                    initialValue: _httpMethod,
                    decoration: const InputDecoration(
                      labelText: 'HTTP request method',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'GET', child: Text('GET')),
                      DropdownMenuItem(value: 'POST', child: Text('POST')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _httpMethod = value);
                      }
                    },
                  ),
                  TextFormField(
                    controller: _httpPollPathController,
                    decoration: const InputDecoration(
                      labelText: 'Polling path (optional)',
                      hintText: '/state',
                    ),
                  ),
                  TextFormField(
                    controller: _pollIntervalController,
                    decoration: const InputDecoration(
                      labelText: 'Poll interval in seconds (0 = off)',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => _validateNumber(
                      value,
                      minimum: 0,
                      label: 'Poll interval',
                    ),
                  ),
                ],
                if (_type == ConnectionType.mqtt) ...[
                  TextFormField(
                    controller: _mqttPublishTopicController,
                    decoration: const InputDecoration(
                      labelText: 'Publish topic',
                      hintText: 'zeroone/command',
                    ),
                  ),
                  TextFormField(
                    controller: _mqttSubscribeTopicController,
                    decoration: const InputDecoration(
                      labelText: 'Subscribe topic',
                      hintText: 'zeroone/response',
                    ),
                  ),
                  DropdownButtonFormField<int>(
                    initialValue: _mqttQos,
                    decoration: const InputDecoration(labelText: 'MQTT QoS'),
                    items: const [
                      DropdownMenuItem(
                        value: 0,
                        child: Text('0 · at most once'),
                      ),
                      DropdownMenuItem(
                        value: 1,
                        child: Text('1 · at least once'),
                      ),
                      DropdownMenuItem(
                        value: 2,
                        child: Text('2 · exactly once'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _mqttQos = value);
                      }
                    },
                  ),
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Broker username (optional)',
                    ),
                  ),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Broker password (optional)',
                    ),
                    obscureText: true,
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto-reconnect'),
                  subtitle: const Text('Retry after an unexpected disconnect.'),
                  value: _autoReconnect,
                  onChanged: (value) => setState(() => _autoReconnect = value),
                ),
                Text(
                  _type == ConnectionType.usbSerial
                      ? 'USB serial uses the selected device and serial framing. '
                            'Android requests USB access when the connection opens.'
                      : _type == ConnectionType.mqtt
                      ? 'Enter the broker host and port, then configure the topics and QoS.'
                      : _type == ConnectionType.http
                      ? 'HTTP polling starts when the connection is active. The text sender performs a manual GET or POST request.'
                      : _type == ConnectionType.wifiUdp
                      ? 'UDP listens on the local port and sends datagrams to the remote host and port.'
                      : 'For Bluetooth, select a nearby BLE device or a paired Classic device from the Connections screen. For Wi-Fi transports, enter a host here or discover one from the Connections screen.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  String? _validateNumber(
    String? value, {
    required int minimum,
    int? maximum,
    required String label,
  }) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final number = int.tryParse(value.trim());
    if (number == null ||
        number < minimum ||
        (maximum != null && number > maximum)) {
      return maximum == null
          ? '$label must be at least $minimum.'
          : '$label must be between $minimum and $maximum.';
    }
    return null;
  }

  String? _optionalText(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  int? _optionalInt(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : int.parse(trimmed);
  }

  void _setCredential(
    Map<String, String> credentials,
    String key,
    String value,
  ) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      credentials.remove(key);
    } else {
      credentials[key] = trimmed;
    }
  }
}
