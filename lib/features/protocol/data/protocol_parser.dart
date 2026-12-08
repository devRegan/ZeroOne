import 'dart:convert';
import 'dart:typed_data';

import '../domain/parsed_data.dart';
import '../domain/protocol_settings.dart';

abstract interface class ParsedDataParser {
  List<ParsedDataValue> add(Uint8List chunk);
  List<ParsedDataValue> finish();
  void reset();
}

class LineDataParser implements ParsedDataParser {
  LineDataParser(this.settings);

  final ProtocolSettings settings;
  final BytesBuilder _buffer = BytesBuilder(copy: true);

  @override
  void reset() => _buffer.clear();

  @override
  List<ParsedDataValue> add(Uint8List chunk) {
    _buffer.add(chunk);
    final bytes = _buffer.takeBytes();
    final text = utf8.decode(bytes, allowMalformed: true);
    final parts = text.split(RegExp(r'\r?\n'));
    if (!text.endsWith('\n')) {
      _buffer.add(utf8.encode(parts.removeLast()));
    }
    final result = <ParsedDataValue>[];
    for (final line in parts.where((line) => line.isNotEmpty)) {
      try {
        result.add(_parseLine(line));
      } on FormatException {
        // Ignore malformed records and keep buffering future input.
      }
    }
    return result;
  }

  @override
  List<ParsedDataValue> finish() {
    final bytes = _buffer.takeBytes();
    if (bytes.isEmpty) return const [];
    try {
      return [_parseLine(utf8.decode(bytes, allowMalformed: false))];
    } on FormatException {
      return const [];
    }
  }

  ParsedDataValue _parseLine(String line) {
    final now = DateTime.now();
    final value = _parseScalar(line.trim());
    if (value == null) throw const FormatException('Malformed line value.');
    return ParsedDataValue(
      name: settings.lineName,
      value: value,
      unit: settings.lineUnit,
      timestamp: now,
    );
  }
}

class KeyValueDataParser implements ParsedDataParser {
  KeyValueDataParser(this.settings);

  final ProtocolSettings settings;
  final BytesBuilder _buffer = BytesBuilder(copy: true);

  @override
  void reset() => _buffer.clear();

  @override
  List<ParsedDataValue> add(Uint8List chunk) {
    _buffer.add(chunk);
    final bytes = _buffer.takeBytes();
    final text = utf8.decode(bytes, allowMalformed: true);
    final lines = text.split(RegExp(r'\r?\n'));
    if (!text.endsWith('\n')) _buffer.add(utf8.encode(lines.removeLast()));
    final result = <ParsedDataValue>[];
    for (final line in lines.where((line) => line.isNotEmpty)) {
      try {
        result.addAll(_parseLine(line));
      } on FormatException {
        // Ignore malformed records.
      }
    }
    return result;
  }

  @override
  List<ParsedDataValue> finish() {
    final bytes = _buffer.takeBytes();
    if (bytes.isEmpty) return const [];
    try {
      return _parseLine(utf8.decode(bytes, allowMalformed: false));
    } on FormatException {
      return const [];
    }
  }

  List<ParsedDataValue> _parseLine(String line) {
    final separator = settings.keyValueSeparator;
    if (!line.contains(separator)) {
      throw const FormatException('Missing separator.');
    }
    final index = line.indexOf(separator);
    final name = line.substring(0, index).trim();
    final raw = line.substring(index + separator.length).trim();
    if (name.isEmpty || raw.isEmpty) {
      throw const FormatException('Malformed key/value data.');
    }
    final value = _parseScalar(raw);
    if (value == null) {
      throw const FormatException('Malformed key/value value.');
    }
    return [
      ParsedDataValue(
        name: name,
        value: value,
        unit: settings.keyValueUnits[name] ?? '',
        timestamp: DateTime.now(),
      ),
    ];
  }
}

class CsvDataParser implements ParsedDataParser {
  CsvDataParser(this.settings);

  final ProtocolSettings settings;
  final BytesBuilder _buffer = BytesBuilder(copy: true);

  @override
  void reset() => _buffer.clear();

  @override
  List<ParsedDataValue> add(Uint8List chunk) {
    _buffer.add(chunk);
    final bytes = _buffer.takeBytes();
    final text = utf8.decode(bytes, allowMalformed: true);
    final rows = text.split(RegExp(r'\r?\n'));
    if (!text.endsWith('\n')) _buffer.add(utf8.encode(rows.removeLast()));
    final result = <ParsedDataValue>[];
    for (final row in rows.where((row) => row.isNotEmpty)) {
      try {
        result.addAll(_parseRow(row));
      } on FormatException {
        // Ignore malformed records.
      }
    }
    return result;
  }

  @override
  List<ParsedDataValue> finish() {
    final bytes = _buffer.takeBytes();
    if (bytes.isEmpty) return const [];
    try {
      return _parseRow(utf8.decode(bytes, allowMalformed: false));
    } on FormatException {
      return const [];
    }
  }

  List<ParsedDataValue> _parseRow(String row) {
    final values = row.split(',');
    if (settings.csvHeaders.isEmpty ||
        values.length != settings.csvHeaders.length) {
      throw const FormatException('CSV row does not match configured headers.');
    }
    final now = DateTime.now();
    final result = <ParsedDataValue>[];
    for (var i = 0; i < values.length; i++) {
      final raw = values[i].trim();
      final value = _parseScalar(raw);
      if (value == null) throw const FormatException('Malformed CSV value.');
      result.add(
        ParsedDataValue(
          name: settings.csvHeaders[i],
          value: value,
          unit: i < settings.csvUnits.length ? settings.csvUnits[i] : '',
          timestamp: now,
        ),
      );
    }
    return result;
  }
}

class JsonLinesDataParser implements ParsedDataParser {
  JsonLinesDataParser(this.settings);

  final ProtocolSettings settings;
  final BytesBuilder _buffer = BytesBuilder(copy: true);

  @override
  void reset() => _buffer.clear();

  @override
  List<ParsedDataValue> add(Uint8List chunk) {
    _buffer.add(chunk);
    final bytes = _buffer.takeBytes();
    final text = utf8.decode(bytes, allowMalformed: true);
    final lines = text.split(RegExp(r'\r?\n'));
    if (!text.endsWith('\n')) _buffer.add(utf8.encode(lines.removeLast()));
    final result = <ParsedDataValue>[];
    for (final line in lines.where((line) => line.isNotEmpty)) {
      try {
        result.addAll(_parseLine(line));
      } on FormatException {
        // Ignore malformed records.
      }
    }
    return result;
  }

  @override
  List<ParsedDataValue> finish() {
    final bytes = _buffer.takeBytes();
    if (bytes.isEmpty) return const [];
    try {
      return _parseLine(utf8.decode(bytes, allowMalformed: false));
    } on FormatException {
      return const [];
    }
  }

  List<ParsedDataValue> _parseLine(String line) {
    final decoded = jsonDecode(line);
    if (decoded is! Map) {
      throw const FormatException('JSON line must be an object.');
    }
    final now = DateTime.now();
    final result = <ParsedDataValue>[];
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is num || value is String || value is bool) {
        result.add(
          ParsedDataValue(
            name: entry.key.toString(),
            value: value,
            unit: settings.jsonUnits[entry.key.toString()] ?? '',
            timestamp: now,
          ),
        );
      }
    }
    return result;
  }
}

class FixedBinaryDataParser implements ParsedDataParser {
  FixedBinaryDataParser(this.settings) {
    settings.binary.validateChecksumLength();
  }

  final ProtocolSettings settings;
  final BytesBuilder _buffer = BytesBuilder(copy: true);

  @override
  void reset() => _buffer.clear();

  @override
  List<ParsedDataValue> add(Uint8List chunk) {
    _buffer.add(chunk);
    var bytes = _buffer.takeBytes();
    final config = settings.binary;
    final header = config.header;
    final packetLength =
        header.length + config.payloadLength + config.checksumLength;
    if (packetLength <= 0) return const [];

    final result = <ParsedDataValue>[];
    var offset = 0;
    while (bytes.length - offset >= packetLength) {
      if (header.isNotEmpty) {
        final found = _findHeader(bytes, offset, header);
        if (found < 0) {
          offset = bytes.length - header.length + 1;
          if (offset < 0) offset = 0;
          break;
        }
        offset = found;
      }
      if (bytes.length - offset < packetLength) break;
      final payloadStart = offset + header.length;
      final payload = Uint8List.sublistView(
        bytes,
        payloadStart,
        payloadStart + config.payloadLength,
      );
      if (_checksumMatches(bytes, offset, config)) {
        result.addAll(_parsePayload(payload, config));
      }
      offset += packetLength;
    }
    _buffer.add(Uint8List.sublistView(bytes, offset));
    return result;
  }

  @override
  List<ParsedDataValue> finish() => const [];

  int _findHeader(Uint8List bytes, int start, Uint8List header) {
    for (var i = start; i <= bytes.length - header.length; i++) {
      var matches = true;
      for (var j = 0; j < header.length; j++) {
        if (bytes[i + j] != header[j]) {
          matches = false;
          break;
        }
      }
      if (matches) return i;
    }
    return -1;
  }

  bool _checksumMatches(
    Uint8List packet,
    int offset,
    BinaryPacketSettings config,
  ) {
    if (config.checksumType == BinaryChecksumType.none) {
      return true;
    }
    final coveredEnd = offset + config.header.length + config.payloadLength;
    final covered = Uint8List.sublistView(packet, offset, coveredEnd);
    final received = Uint8List.sublistView(
      packet,
      coveredEnd,
      coveredEnd + config.checksumLength,
    );
    final expected = _checksum(covered, config);
    if (config.checksumLength == 1) return received[0] == expected & 0xff;
    final little =
        config.checksumType == BinaryChecksumType.sum16Le ||
        config.checksumType == BinaryChecksumType.crc16Modbus;
    return little
        ? received[0] == (expected & 0xff) &&
              received[1] == ((expected >> 8) & 0xff)
        : received[0] == ((expected >> 8) & 0xff) &&
              received[1] == (expected & 0xff);
  }

  int _checksum(Uint8List bytes, BinaryPacketSettings config) {
    switch (config.checksumType) {
      case BinaryChecksumType.sum8:
        return bytes.fold<int>(0, (sum, byte) => (sum + byte) & 0xff);
      case BinaryChecksumType.sum16Le:
      case BinaryChecksumType.sum16Be:
        return bytes.fold<int>(0, (sum, byte) => (sum + byte) & 0xffff);
      case BinaryChecksumType.crc16Modbus:
        var crc = 0xffff;
        for (final byte in bytes) {
          crc ^= byte;
          for (var i = 0; i < 8; i++) {
            crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xa001 : crc >> 1;
          }
        }
        return crc & 0xffff;
      case BinaryChecksumType.none:
        return 0;
    }
  }

  List<ParsedDataValue> _parsePayload(
    Uint8List payload,
    BinaryPacketSettings config,
  ) {
    final now = DateTime.now();
    final result = <ParsedDataValue>[];
    for (final field in config.fields) {
      final size = _binarySize(field.type);
      if (field.offset < 0 || field.offset + size > payload.length) continue;
      final value = _readBinary(payload, field.offset, field.type);
      if (value != null) {
        result.add(
          ParsedDataValue(
            name: field.name,
            value: value,
            unit: field.unit,
            timestamp: now,
          ),
        );
      }
    }
    return result;
  }
}

class ProtocolParserFactory {
  const ProtocolParserFactory();

  ParsedDataParser create(ProtocolSettings settings) {
    switch (settings.parserType) {
      case ProtocolParserType.line:
        return LineDataParser(settings);
      case ProtocolParserType.keyValue:
        return KeyValueDataParser(settings);
      case ProtocolParserType.csv:
        return CsvDataParser(settings);
      case ProtocolParserType.jsonLines:
        return JsonLinesDataParser(settings);
      case ProtocolParserType.binary:
        return FixedBinaryDataParser(settings);
    }
  }
}

Object? _parseScalar(String raw) {
  if (raw == 'true') return true;
  if (raw == 'false') return false;
  final integer = int.tryParse(raw);
  if (integer != null) return integer;
  return double.tryParse(raw);
}

int _binarySize(BinaryValueType type) => switch (type) {
  BinaryValueType.uint8 || BinaryValueType.int8 => 1,
  BinaryValueType.uint16Le ||
  BinaryValueType.uint16Be ||
  BinaryValueType.int16Le ||
  BinaryValueType.int16Be => 2,
  BinaryValueType.uint32Le ||
  BinaryValueType.uint32Be ||
  BinaryValueType.int32Le ||
  BinaryValueType.int32Be ||
  BinaryValueType.float32Le ||
  BinaryValueType.float32Be => 4,
  BinaryValueType.float64Le || BinaryValueType.float64Be => 8,
};

Object? _readBinary(Uint8List bytes, int offset, BinaryValueType type) {
  final byteData = ByteData.sublistView(bytes);
  switch (type) {
    case BinaryValueType.uint8:
      return bytes[offset];
    case BinaryValueType.int8:
      return byteData.getInt8(offset);
    case BinaryValueType.uint16Le:
      return byteData.getUint16(offset, Endian.little);
    case BinaryValueType.uint16Be:
      return byteData.getUint16(offset, Endian.big);
    case BinaryValueType.int16Le:
      return byteData.getInt16(offset, Endian.little);
    case BinaryValueType.int16Be:
      return byteData.getInt16(offset, Endian.big);
    case BinaryValueType.uint32Le:
      return byteData.getUint32(offset, Endian.little);
    case BinaryValueType.uint32Be:
      return byteData.getUint32(offset, Endian.big);
    case BinaryValueType.int32Le:
      return byteData.getInt32(offset, Endian.little);
    case BinaryValueType.int32Be:
      return byteData.getInt32(offset, Endian.big);
    case BinaryValueType.float32Le:
      return byteData.getFloat32(offset, Endian.little);
    case BinaryValueType.float32Be:
      return byteData.getFloat32(offset, Endian.big);
    case BinaryValueType.float64Le:
      return byteData.getFloat64(offset, Endian.little);
    case BinaryValueType.float64Be:
      return byteData.getFloat64(offset, Endian.big);
  }
}
