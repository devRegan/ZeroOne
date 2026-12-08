import 'dart:convert';

import 'sensor_session_repository.dart';

abstract final class SensorSessionExport {
  static String csv(List<SensorSample> samples) {
    final buffer = StringBuffer('timestamp,name,value,unit\n');
    for (final sample in samples) {
      buffer
        ..write(_csvEscape(sample.timestamp.toIso8601String()))
        ..write(',')
        ..write(_csvEscape(sample.name))
        ..write(',')
        ..write(sample.value)
        ..write(',')
        ..writeln(_csvEscape(sample.unit));
    }
    return buffer.toString();
  }

  static String json(List<SensorSample> samples) =>
      const JsonEncoder.withIndent('  ').convert([
        for (final sample in samples)
          {
            'timestamp': sample.timestamp.toIso8601String(),
            'name': sample.name,
            'value': sample.value,
            'unit': sample.unit,
          },
      ]);

  static String _csvEscape(String value) => '"${value.replaceAll('"', '""')}"';
}
