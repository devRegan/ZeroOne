import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:multicast_dns/multicast_dns.dart';

import '../../../core/logging/app_logger.dart';
import 'wifi_platform_service.dart';

class WifiDiscoveredDevice {
  const WifiDiscoveredDevice({
    required this.serviceName,
    required this.host,
    required this.address,
    required this.port,
  });

  final String serviceName;
  final String host;
  final InternetAddress address;
  final int port;
}

class WifiSubnetScanResult {
  const WifiSubnetScanResult({required this.address, required this.openPorts});

  final InternetAddress address;
  final List<int> openPorts;
}

typedef WifiTcpPortProbe = Future<bool> Function(
  InternetAddress address,
  int port,
  Duration timeout,
);

class WifiDeviceDiscovery {
  const WifiDeviceDiscovery({
    this.platformService = const WifiPlatformService(),
    this.tcpPortProbe = _tcpPortIsOpen,
  });

  static const commonTcpPorts = [80, 81, 1883, 3333];
  static const maxSubnetScanHosts = 256;

  static const serviceTypes = {
    '_zeroone._tcp.local',
    '_zeroone-ws._tcp.local',
    '_zeroone-mqtt._tcp.local',
    '_mqtt._tcp.local',
    '_http._tcp.local',
  };

  final WifiPlatformService platformService;
  final WifiTcpPortProbe tcpPortProbe;

  static String? suggestedPrivateSubnet(String host) {
    final address = InternetAddress.tryParse(host.trim());
    if (address == null ||
        address.type != InternetAddressType.IPv4 ||
        !_isPrivateIpv4(_ipv4ToInt(address))) {
      return null;
    }
    final octets = address.address.split('.');
    return '${octets[0]}.${octets[1]}.${octets[2]}.0/24';
  }

  Future<List<WifiSubnetScanResult>> scanSubnet(
    String cidr, {
    List<int> ports = commonTcpPorts,
    Duration timeout = const Duration(milliseconds: 350),
    int concurrency = 32,
    void Function(int completed, int total)? onProgress,
  }) async {
    final hosts = _parsePrivateSubnet(cidr);
    if (ports.isEmpty ||
        ports.length > 8 ||
        ports.any((port) => port < 1 || port > 65535)) {
      throw const FormatException(
        'Choose between 1 and 8 valid TCP ports to scan.',
      );
    }
    if (timeout <= Duration.zero || timeout > const Duration(seconds: 2)) {
      throw const FormatException('Scan timeout must be between 1 ms and 2 s.');
    }
    if (concurrency < 1 || concurrency > 64) {
      throw const FormatException('Scan concurrency must be between 1 and 64.');
    }

    final results = <WifiSubnetScanResult>[];
    var nextHost = 0;
    var completed = 0;
    Future<void> worker() async {
      while (nextHost < hosts.length) {
        final host = hosts[nextHost++];
        final openPorts = <int>[];
        for (final port in ports) {
          if (await tcpPortProbe(host, port, timeout)) {
            openPorts.add(port);
          }
        }
        if (openPorts.isNotEmpty) {
          results.add(
            WifiSubnetScanResult(
              address: host,
              openPorts: List.unmodifiable(openPorts),
            ),
          );
        }
        onProgress?.call(++completed, hosts.length);
      }
    }

    await Future.wait([
      for (var index = 0; index < concurrency && index < hosts.length; index++)
        worker(),
    ]);
    results.sort(
      (left, right) =>
          _ipv4ToInt(left.address).compareTo(_ipv4ToInt(right.address)),
    );
    return results;
  }

  Future<List<WifiDiscoveredDevice>> discover({
    String? serviceType,
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final client = MDnsClient();
    await platformService.acquireMulticastLock();
    try {
      await client.start(
        onError: (Object error, StackTrace stackTrace) {
          appLogger.w('mDNS discovery reported an error.', error: error);
        },
      );
      final devices = <String, WifiDiscoveredDevice>{};
      final serviceTypesToQuery = serviceType == null
          ? serviceTypes
          : {serviceType};
      for (final currentServiceType in serviceTypesToQuery) {
        final pointers = await client
            .lookup<PtrResourceRecord>(
              ResourceRecordQuery.serverPointer(currentServiceType),
              timeout: timeout,
            )
            .toList()
            .timeout(timeout + const Duration(seconds: 1));
        for (final pointer in pointers) {
          final services = await client
              .lookup<SrvResourceRecord>(
                ResourceRecordQuery.service(pointer.domainName),
                timeout: timeout,
              )
              .toList()
              .timeout(timeout + const Duration(seconds: 1));
          for (final service in services) {
            final addresses = await client
                .lookup<IPAddressResourceRecord>(
                  ResourceRecordQuery.addressIPv4(service.target),
                  timeout: timeout,
                )
                .toList()
                .timeout(timeout + const Duration(seconds: 1));
            for (final record in addresses) {
              final device = WifiDiscoveredDevice(
                serviceName: pointer.domainName,
                host: service.target,
                address: record.address,
                port: service.port,
              );
              devices['${device.serviceName}|${device.address.address}|${device.port}'] =
                  device;
            }
          }
        }
      }
      return devices.values.toList(growable: false);
    } finally {
      client.stop();
      await platformService.releaseMulticastLock();
    }
  }

  static List<InternetAddress> _parsePrivateSubnet(String cidr) {
    final parts = cidr.trim().split('/');
    if (parts.length != 2) {
      throw const FormatException(
        'Enter a private IPv4 subnet in CIDR format.',
      );
    }
    final address = InternetAddress.tryParse(parts[0]);
    final prefix = int.tryParse(parts[1]);
    if (address == null ||
        address.type != InternetAddressType.IPv4 ||
        prefix == null ||
        prefix < 8 ||
        prefix > 32) {
      throw const FormatException(
        'Enter a valid private IPv4 subnet in CIDR format.',
      );
    }

    final addressValue = _ipv4ToInt(address);
    final hostBits = 32 - prefix;
    final subnetSize = 1 << hostBits;
    final mask = 0xffffffff ^ (subnetSize - 1);
    final network = addressValue & mask;
    final broadcast = network + subnetSize - 1;
    if (broadcast - network - 1 > WifiDeviceDiscovery.maxSubnetScanHosts ||
        !_isPrivateIpv4(network) ||
        !_isPrivateIpv4(broadcast)) {
      throw const FormatException(
        'Subnet scan is limited to private IPv4 ranges with at most 256 hosts.',
      );
    }

    final firstHost = prefix >= 31 ? network : network + 1;
    final lastHost = prefix >= 31 ? broadcast : broadcast - 1;
    return [
      for (var value = firstHost; value <= lastHost; value++)
        InternetAddress.fromRawAddress(Uint8List.fromList(_intToIpv4(value))),
    ];
  }

  static bool _isPrivateIpv4(int value) {
    final firstOctet = value >> 24;
    final secondOctet = (value >> 16) & 0xff;
    return firstOctet == 10 ||
        (firstOctet == 172 && secondOctet >= 16 && secondOctet <= 31) ||
        (firstOctet == 192 && secondOctet == 168);
  }

  static int _ipv4ToInt(InternetAddress address) {
    final bytes = address.rawAddress;
    return (bytes[0] << 24) | (bytes[1] << 16) | (bytes[2] << 8) | bytes[3];
  }

  static List<int> _intToIpv4(int value) => [
    (value >> 24) & 0xff,
    (value >> 16) & 0xff,
    (value >> 8) & 0xff,
    value & 0xff,
  ];

  static Future<bool> _tcpPortIsOpen(
    InternetAddress address,
    int port,
    Duration timeout,
  ) async {
    Socket? socket;
    try {
      socket = await Socket.connect(address, port, timeout: timeout);
      return true;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } finally {
      socket?.destroy();
    }
  }

  static Future<InternetAddress> resolveHost(
    String host, {
    WifiPlatformService platformService = const WifiPlatformService(),
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final value = host.trim();
    final literalAddress = InternetAddress.tryParse(value);
    if (literalAddress != null) {
      return literalAddress;
    }
    if (value.isEmpty) {
      throw const FormatException('Host or IP address cannot be empty.');
    }
    if (value.toLowerCase().endsWith('.local')) {
      final client = MDnsClient();
      await platformService.acquireMulticastLock();
      try {
        await client.start();
        final addresses = await client
            .lookup<IPAddressResourceRecord>(
              ResourceRecordQuery.addressIPv4(value),
              timeout: timeout,
            )
            .toList()
            .timeout(timeout + const Duration(seconds: 1));
        if (addresses.isEmpty) {
          throw SocketException('No mDNS address found for "$value".');
        }
        return addresses.first.address;
      } finally {
        client.stop();
        await platformService.releaseMulticastLock();
      }
    }
    try {
      final addresses = await InternetAddress.lookup(value).timeout(timeout);
      if (addresses.isEmpty) {
        throw SocketException('No address found for "$value".');
      }
      return addresses.first;
    } on SocketException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        SocketException('Could not resolve "$value": ${error.message}'),
        stackTrace,
      );
    }
  }
}
