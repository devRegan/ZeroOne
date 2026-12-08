import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../data/wifi_platform_service.dart';
import '../domain/permission_purpose.dart';
import 'permission_rationale_screen.dart';

class WifiProvisioningScreen extends ConsumerStatefulWidget {
  const WifiProvisioningScreen({super.key});

  @override
  ConsumerState<WifiProvisioningScreen> createState() =>
      _WifiProvisioningScreenState();
}

class _WifiProvisioningScreenState
    extends ConsumerState<WifiProvisioningScreen> {
  final _hostController = TextEditingController(text: '192.168.4.1');
  final _ssidController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSending = false;
  String? _message;
  bool _hasError = false;

  @override
  void dispose() {
    _hostController.dispose();
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<bool> _requestLocalNetworkAccess() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final granted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const PermissionRationaleScreen(
          purpose: PermissionPurpose.localNetworkConnection,
        ),
      ),
    );
    return granted == true;
  }

  Future<void> _openWifiSettings() async {
    try {
      await const WifiPlatformService().openWifiSettings();
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not open Wi-Fi settings.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() {
          _hasError = true;
          _message = 'Could not open Wi-Fi settings: $error';
        });
      }
    }
  }

  Future<void> _sendCredentials() async {
    if (!await _requestLocalNetworkAccess() || !mounted) {
      return;
    }
    final host = _hostController.text.trim();
    final ssid = _ssidController.text.trim();
    final password = _passwordController.text;
    if (host.isEmpty || ssid.isEmpty) {
      setState(() {
        _hasError = true;
        _message = 'Enter the ESP access-point address and target Wi-Fi name.';
      });
      return;
    }

    final uri = Uri(
      scheme: 'http',
      host: host,
      port: host.contains(':') ? null : 80,
      path: '/wifi',
    );
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    setState(() {
      _isSending = true;
      _message = null;
    });
    try {
      final request = await client
          .postUrl(uri)
          .timeout(const Duration(seconds: 8));
      request.headers.contentType = ContentType(
        'application',
        'x-www-form-urlencoded',
      );
      request.write(
        Uri(queryParameters: {'ssid': ssid, 'password': password}).query,
      );
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      final responseText = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'ESP returned HTTP ${response.statusCode}'
          '${responseText.trim().isEmpty ? '' : ': ${responseText.trim()}'}',
          uri: uri,
        );
      }
      if (mounted) {
        setState(() {
          _hasError = false;
          _message = responseText.trim().isEmpty
              ? 'Wi-Fi credentials sent to the ESP.'
              : responseText.trim();
        });
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not send Wi-Fi credentials to the ESP.',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() {
          _hasError = true;
          _message =
              'Could not reach $host. Join the ESP access point, check its '
              'address, and try again. Details: $error';
        });
      }
    } finally {
      client.close(force: true);
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ESP Wi-Fi provisioning')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '1. Put the ESP32 in AP setup mode. '
          '2. Open Android Wi-Fi settings and join its access point. '
          '3. Return here and send the home Wi-Fi credentials.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Wi-Fi switching is user controlled'),
          subtitle: Text(
            'Android will not silently change networks. Choose the ESP access '
            'point yourself, then return to ZeroOne. The test sketch uses '
            '192.168.4.1/wifi.',
          ),
        ),
        OutlinedButton.icon(
          onPressed: _openWifiSettings,
          icon: const Icon(Icons.settings),
          label: const Text('Open Wi-Fi settings'),
        ),
        TextField(
          controller: _hostController,
          decoration: const InputDecoration(
            labelText: 'ESP access-point IP address',
            hintText: '192.168.4.1',
          ),
          keyboardType: TextInputType.url,
        ),
        TextField(
          controller: _ssidController,
          decoration: const InputDecoration(
            labelText: 'Home Wi-Fi name (SSID)',
          ),
          textInputAction: TextInputAction.next,
        ),
        TextField(
          controller: _passwordController,
          decoration: const InputDecoration(labelText: 'Home Wi-Fi password'),
          obscureText: true,
          onSubmitted: (_) => _sendCredentials(),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _isSending ? null : _sendCredentials,
          icon: _isSending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send),
          label: Text(_isSending ? 'Sending...' : 'Send credentials to ESP'),
        ),
        if (_message != null) ...[
          const SizedBox(height: 12),
          Text(
            _message!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: _hasError
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ],
    ),
  );
}
