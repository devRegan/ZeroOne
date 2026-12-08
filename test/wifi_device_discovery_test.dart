import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/connections/data/wifi_device_discovery.dart';

void main() {
  test(
    'subnet scan probes bounded private hosts and returns open ports',
    () async {
      final probed = <String>[];
      final progress = <(int, int)>[];
      final discovery = WifiDeviceDiscovery(
        tcpPortProbe: (address, port, timeout) async {
          probed.add('${address.address}:$port');
          return (address.address == '192.168.4.9' && port == 80) ||
              (address.address == '192.168.4.10' && port == 1883);
        },
      );

      final results = await discovery.scanSubnet(
        '192.168.4.8/30',
        onProgress: (completed, total) => progress.add((completed, total)),
      );

      expect(results, hasLength(2));
      expect(results[0].address.address, '192.168.4.9');
      expect(results[0].openPorts, [80]);
      expect(results[1].address.address, '192.168.4.10');
      expect(results[1].openPorts, [1883]);
      expect(probed, hasLength(8));
      expect(progress, containsAll([(1, 2), (2, 2)]));
    },
  );

  test('subnet scan rejects non-private or overly large ranges', () async {
    final discovery = WifiDeviceDiscovery(
      tcpPortProbe: (
        InternetAddress address,
        int port,
        Duration timeout,
      ) async => false,
    );

    await expectLater(
      discovery.scanSubnet('8.8.8.0/30'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      discovery.scanSubnet('10.0.0.0/16'),
      throwsA(isA<FormatException>()),
    );
  });

  test('suggests a /24 only for private IPv4 addresses', () {
    expect(
      WifiDeviceDiscovery.suggestedPrivateSubnet('192.168.0.121'),
      '192.168.0.0/24',
    );
    expect(WifiDeviceDiscovery.suggestedPrivateSubnet('esp32.local'), isNull);
    expect(WifiDeviceDiscovery.suggestedPrivateSubnet('8.8.8.8'), isNull);
  });
}
