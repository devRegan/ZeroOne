import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../connections/domain/permission_purpose.dart';
import '../../connections/providers/connection_providers.dart';
import '../domain/camera_stream_settings.dart';
import '../providers/camera_stream_provider.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  final _portController = TextEditingController(text: '8080');
  final _endpointController = TextEditingController(
    text: 'tcp://192.168.1.50:9000',
  );
  final _widthController = TextEditingController(text: '640');
  final _heightController = TextEditingController(text: '480');
  CameraStreamMode _mode = CameraStreamMode.mjpegServer;
  CameraPushTransport _pushTransport = CameraPushTransport.tcp;
  List<NetworkInterface> _interfaces = [];
  bool _working = false;
  String? _message;

  @override
  void dispose() {
    _portController.dispose();
    _endpointController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(cameraStreamSessionProvider);
    return MakerHubScaffold(
      title: 'Camera sharing',
      selectedIndex: 2,
      child: AnimatedBuilder(
        animation: session,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Share this phone camera with a device on your local Wi-Fi.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            _buildPreview(session),
            const SizedBox(height: 12),
            _buildSettings(session),
            const SizedBox(height: 12),
            _buildStreamControls(session),
            if (session.isStreaming) ...[
              const SizedBox(height: 12),
              _buildLiveStats(session),
            ],
            if (_message != null || session.errorMessage != null) ...[
              const SizedBox(height: 12),
              _buildMessage(session.errorMessage ?? _message!),
            ],
            const SizedBox(height: 12),
            _buildHelpText(),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(CameraStreamSession session) {
    final camera = session.cameraController;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: camera?.value.isInitialized == true
            ? camera!.value.aspectRatio
            : 4 / 3,
        child: camera?.value.isInitialized == true
            ? CameraPreview(camera!)
            : Center(
                child: session.isBusy || _working
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.camera_alt_outlined, size: 44),
                          const SizedBox(height: 8),
                          const Text('Camera preview is stopped.'),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: _startPreview,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Start preview'),
                          ),
                        ],
                      ),
              ),
      ),
    );
  }

  Widget _buildSettings(CameraStreamSession session) {
    final settings = session.settings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Camera settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<CameraResolutionPreset>(
                  key: const Key('camera-resolution'),
                  value: settings.resolution,
                  onChanged: (value) {
                    if (value != null) {
                      _updateSettings(
                        session,
                        settings.copyWith(resolution: value),
                      );
                    }
                  },
                  items: [
                    for (final preset in CameraResolutionPreset.values)
                      DropdownMenuItem(
                        value: preset,
                        child: Text(
                          preset == CameraResolutionPreset.custom
                              ? 'Custom size'
                              : '${preset.label} (${preset.width}×${preset.height})',
                        ),
                      ),
                  ],
                ),
                DropdownButton<bool>(
                  key: const Key('camera-facing'),
                  value: settings.useFrontCamera,
                  onChanged: (value) {
                    if (value != null) {
                      _updateSettings(
                        session,
                        settings.copyWith(useFrontCamera: value),
                      );
                    }
                  },
                  items: const [
                    DropdownMenuItem(value: false, child: Text('Back camera')),
                    DropdownMenuItem(value: true, child: Text('Front camera')),
                  ],
                ),
                DropdownButton<int>(
                  key: const Key('camera-rotation'),
                  value: settings.rotationDegrees,
                  onChanged: (value) {
                    if (value != null) {
                      _updateSettings(
                        session,
                        settings.copyWith(rotationDegrees: value),
                      );
                    }
                  },
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Rotate 0°')),
                    DropdownMenuItem(value: 90, child: Text('Rotate 90°')),
                    DropdownMenuItem(value: 180, child: Text('Rotate 180°')),
                    DropdownMenuItem(value: 270, child: Text('Rotate 270°')),
                  ],
                ),
              ],
            ),
            if (settings.resolution == CameraResolutionPreset.custom) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('camera-custom-width'),
                      controller: _widthController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Width'),
                      onSubmitted: (_) => _applyCustomSize(session),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('camera-custom-height'),
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Height'),
                      onSubmitted: (_) => _applyCustomSize(session),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Apply custom size',
                    onPressed: () => _applyCustomSize(session),
                    icon: const Icon(Icons.check),
                  ),
                ],
              ),
            ],
            _slider(
              title: 'FPS',
              value: settings.framesPerSecond.toDouble(),
              min: 1,
              max: 30,
              divisions: 29,
              label: '${settings.framesPerSecond} fps',
              onChanged: (value) => _updateSettings(
                session,
                settings.copyWith(framesPerSecond: value.round()),
              ),
            ),
            _slider(
              title: 'JPEG quality',
              value: settings.jpegQuality.toDouble(),
              min: 20,
              max: 95,
              divisions: 15,
              label: '${settings.jpegQuality}%',
              onChanged: (value) => _updateSettings(
                session,
                settings.copyWith(jpegQuality: (value / 5).round() * 5),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Grayscale'),
              value: settings.grayscale,
              onChanged: (value) =>
                  _updateSettings(session, settings.copyWith(grayscale: value)),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Flip horizontally'),
              value: settings.flipHorizontal,
              onChanged: (value) => _updateSettings(
                session,
                settings.copyWith(flipHorizontal: value),
              ),
            ),
            SwitchListTile.adaptive(
              key: const Key('camera-low-bandwidth'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Lower-bandwidth mode'),
              subtitle: const Text('320×240, max 8 FPS, JPEG quality 25–45'),
              value: settings.lowBandwidth,
              onChanged: (value) => _updateSettings(
                session,
                settings.copyWith(lowBandwidth: value),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String label,
    required ValueChanged<double> onChanged,
  }) => Row(
    children: [
      SizedBox(width: 86, child: Text(title)),
      Expanded(
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: label,
          onChanged: onChanged,
        ),
      ),
      SizedBox(width: 52, child: Text(label, textAlign: TextAlign.end)),
    ],
  );

  Widget _buildStreamControls(CameraStreamSession session) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Share mode', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButton<CameraStreamMode>(
            key: const Key('camera-share-mode'),
            value: _mode,
            isExpanded: true,
            onChanged: session.isStreaming
                ? null
                : (value) {
                    if (value != null) setState(() => _mode = value);
                  },
            items: const [
              DropdownMenuItem(
                value: CameraStreamMode.mjpegServer,
                child: Text('Phone hosts MJPEG'),
              ),
              DropdownMenuItem(
                value: CameraStreamMode.push,
                child: Text('Push frames to a device'),
              ),
              DropdownMenuItem(
                value: CameraStreamMode.snapshot,
                child: Text('Snapshot only'),
              ),
            ],
          ),
          if (_mode == CameraStreamMode.mjpegServer) ...[
            TextField(
              key: const Key('camera-server-port'),
              controller: _portController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'HTTP port (1024–65535)',
                prefixIcon: Icon(Icons.settings_ethernet),
              ),
            ),
          ],
          if (_mode == CameraStreamMode.push) ...[
            DropdownButton<CameraPushTransport>(
              key: const Key('camera-push-transport'),
              value: _pushTransport,
              isExpanded: true,
              onChanged: session.isStreaming
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _pushTransport = value);
                      }
                    },
              items: const [
                DropdownMenuItem(
                  value: CameraPushTransport.tcp,
                  child: Text('TCP (length-prefixed JPEG frames)'),
                ),
                DropdownMenuItem(
                  value: CameraPushTransport.webSocket,
                  child: Text('WebSocket (binary JPEG messages)'),
                ),
                DropdownMenuItem(
                  value: CameraPushTransport.httpPost,
                  child: Text('HTTP POST (one JPEG per request)'),
                ),
              ],
            ),
            TextField(
              key: const Key('camera-push-endpoint'),
              controller: _endpointController,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: switch (_pushTransport) {
                  CameraPushTransport.tcp => 'tcp://host:port',
                  CameraPushTransport.webSocket => 'ws://host/path',
                  CameraPushTransport.httpPost => 'http://host/path',
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!session.isStreaming)
                FilledButton.icon(
                  key: const Key('camera-start-sharing'),
                  onPressed: session.isBusy || _working
                      ? null
                      : () => _startSharing(session),
                  icon: const Icon(Icons.wifi_tethering),
                  label: Text(
                    _mode == CameraStreamMode.snapshot
                        ? 'Capture snapshot'
                        : session.isPreviewing
                        ? 'Start sharing'
                        : 'Start camera and sharing',
                  ),
                ),
              if (session.isStreaming)
                FilledButton.tonalIcon(
                  key: const Key('camera-stop-sharing'),
                  onPressed: session.isBusy
                      ? null
                      : () => _stopSharing(session),
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Stop sharing'),
                ),
              if (session.isPreviewing && !session.isStreaming)
                OutlinedButton.icon(
                  onPressed: session.isBusy || _working
                      ? null
                      : () => _stopPreview(session),
                  icon: const Icon(Icons.videocam_off_outlined),
                  label: const Text('Stop preview'),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _buildLiveStats(CameraStreamSession session) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Live stream', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              Text('Capture ${session.framesPerSecond.toStringAsFixed(1)} FPS'),
              Text('${session.kilobitsPerSecond.toStringAsFixed(1)} kbit/s'),
              Text('${session.connectedClients} connected client(s)'),
              Text(
                '${session.settings.outputWidth}×${session.settings.outputHeight} '
                'at ${session.settings.outputFramesPerSecond} FPS',
              ),
            ],
          ),
          if (_mode == CameraStreamMode.mjpegServer) ...[
            const SizedBox(height: 8),
            if (session.serverPort case final serverPort?)
              for (final address in _interfaces.expand(
                (interface) => interface.addresses.where(
                  (item) =>
                      item.address.startsWith('10.') ||
                      item.address.startsWith('192.168.') ||
                      RegExp(r'^172\.(1[6-9]|2[0-9]|3[01])\.')
                          .hasMatch(item.address),
                ),
              ))
                SelectableText(
                  'http://${address.address}:$serverPort/stream',
                  key: Key('camera-stream-url-${address.address}'),
                ),
            const Text('Snapshot endpoint: /snapshot'),
            TextButton.icon(
              onPressed: _refreshInterfaces,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh phone Wi-Fi addresses'),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _buildHelpText() => const Card(
    child: Padding(
      padding: EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Keep the phone and receiver on the same Wi-Fi network. The MJPEG '
            'URL is available only while sharing is active and is reachable '
            'by devices on that network.',
          ),
          SizedBox(height: 8),
          Text(
            'TCP push sends a 4-byte big-endian frame length followed by JPEG '
            'bytes. WebSocket sends one binary JPEG message per frame. HTTP '
            'POST sends one image/jpeg request per frame.',
          ),
          SizedBox(height: 8),
          Text(
            'An ongoing Android notification indicates camera sharing. Start '
            'sharing while the app is visible; Android restricts starting a '
            'camera foreground service from the background.',
          ),
        ],
      ),
    ),
  );

  Widget _buildMessage(String message) => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    child: Padding(padding: const EdgeInsets.all(12), child: Text(message)),
  );

  Future<void> _startPreview() async {
    final session = ref.read(cameraStreamSessionProvider);
    await _runAction(() async {
      if (!await _requestPermission(PermissionPurpose.cameraStreaming)) return;
      await session.startPreview();
    });
  }

  Future<void> _startSharing(CameraStreamSession session) async {
    await _runAction(() async {
      if (!await _requestPermission(PermissionPurpose.cameraStreaming)) return;
      if (_mode == CameraStreamMode.snapshot) {
        final snapshot = await session.captureSnapshot();
        await _saveSnapshot(snapshot);
        return;
      }
      if (!await _requestPermission(PermissionPurpose.localNetworkConnection)) {
        return;
      }
      if (!await _requestPermission(
        PermissionPurpose.backgroundNotifications,
      )) {
        return;
      }
      final port = int.tryParse(_portController.text.trim());
      if (_mode == CameraStreamMode.mjpegServer &&
          (port == null || port < 1024 || port > 65535)) {
        throw const FormatException('Choose a server port from 1024 to 65535.');
      }
      final endpoint = _mode == CameraStreamMode.push
          ? Uri.tryParse(_endpointController.text.trim())
          : null;
      if (_mode == CameraStreamMode.push &&
          (endpoint == null || endpoint.host.isEmpty)) {
        throw const FormatException('Enter a valid push endpoint URL.');
      }
      await session.startStreaming(
        mode: _mode,
        port: port ?? 8080,
        pushTransport: _mode == CameraStreamMode.push ? _pushTransport : null,
        pushEndpoint: endpoint,
      );
      if (_mode == CameraStreamMode.mjpegServer) {
        await _refreshInterfaces();
      }
    });
  }

  Future<void> _stopSharing(CameraStreamSession session) =>
      _runAction(session.stopStreaming);

  Future<void> _stopPreview(CameraStreamSession session) =>
      _runAction(session.stopPreview);

  Future<bool> _requestPermission(PermissionPurpose purpose) async {
    final outcome = await ref
        .read(connectionPermissionServiceProvider)
        .request(purpose);
    if (!outcome.granted) {
      final permission = outcome.deniedPermission;
      setState(() {
        _message = permission == null
            ? '${purpose.title} permission was not granted.'
            : '${purpose.title} permission was not granted '
                  '(${permission.name}). Check Android app settings.';
      });
      return false;
    }
    return true;
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _working = true;
      _message = null;
    });
    try {
      await action();
    } catch (error, stackTrace) {
      appLogger.e(
        'Camera sharing action failed.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) setState(() => _message = error.toString());
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _updateSettings(
    CameraStreamSession session,
    CameraStreamSettings settings,
  ) async {
    try {
      await session.updateSettings(settings);
      if (mounted) setState(() => _message = null);
    } catch (error) {
      if (mounted) setState(() => _message = error.toString());
    }
  }

  Future<void> _applyCustomSize(CameraStreamSession session) async {
    final width = int.tryParse(_widthController.text.trim());
    final height = int.tryParse(_heightController.text.trim());
    if (width == null || height == null) {
      setState(() => _message = 'Enter a whole-number width and height.');
      return;
    }
    await _updateSettings(
      session,
      session.settings.copyWith(customWidth: width, customHeight: height),
    );
  }

  Future<void> _refreshInterfaces() async {
    try {
      final interfaces = await ref
          .read(cameraStreamSessionProvider)
          .localIpv4Interfaces();
      if (mounted) setState(() => _interfaces = interfaces);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not list local camera stream addresses.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _message = 'Could not list Wi-Fi addresses: $error');
      }
    }
  }

  Future<void> _saveSnapshot(Uint8List jpeg) async {
    try {
      final destination = await FilePicker.saveFile(
        fileName: 'zeroone-camera-${DateTime.now().millisecondsSinceEpoch}.jpg',
        bytes: jpeg,
        mimeType: 'image/jpeg',
        dialogTitle: 'Save camera snapshot',
      );
      if (destination != null && mounted) {
        setState(() => _message = 'Snapshot saved to $destination');
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save camera snapshot.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) setState(() => _message = 'Could not save snapshot: $error');
    }
  }
}
