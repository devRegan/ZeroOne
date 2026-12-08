import 'dart:convert';
import 'dart:typed_data';

import '../domain/protocol_settings.dart';

abstract interface class CommandBuilder {
  Uint8List build(Map<String, Object?> variables);
}

class PlainTextCommandBuilder implements CommandBuilder {
  const PlainTextCommandBuilder({this.suffix = '\n', this.encoding = utf8});

  final String suffix;
  final Encoding encoding;

  @override
  Uint8List build(Map<String, Object?> variables) =>
      Uint8List.fromList(encoding.encode('${variables['text'] ?? ''}$suffix'));
}

class TemplateCommandBuilder implements CommandBuilder {
  const TemplateCommandBuilder(this.template);

  final String template;

  @override
  Uint8List build(Map<String, Object?> variables) {
    var result = template;
    for (final entry in variables.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value.toString());
    }
    return Uint8List.fromList(utf8.encode(result));
  }
}

class JsonCommandBuilder implements CommandBuilder {
  const JsonCommandBuilder({this.pretty = false});

  final bool pretty;

  @override
  Uint8List build(Map<String, Object?> variables) {
    final text = pretty
        ? const JsonEncoder.withIndent('  ').convert(variables)
        : jsonEncode(variables);
    return Uint8List.fromList(utf8.encode(text));
  }
}

class BinaryFrameCommandBuilder implements CommandBuilder {
  const BinaryFrameCommandBuilder(this.settings);

  final BinaryPacketSettings settings;

  @override
  Uint8List build(Map<String, Object?> variables) {
    settings.validateChecksumLength();
    final packet = Uint8List(
      settings.header.length + settings.payloadLength + settings.checksumLength,
    );
    packet.setRange(0, settings.header.length, settings.header);
    final payloadStart = settings.header.length;
    for (final field in settings.fields) {
      final offset = payloadStart + field.offset;
      final value = variables[field.name];
      if (value == null) continue;
      _writeValue(packet, offset, field.type, value);
    }
    final checksumEnd = payloadStart + settings.payloadLength;
    if (settings.checksumType != BinaryChecksumType.none &&
        settings.checksumLength > 0) {
      final covered = Uint8List.sublistView(packet, 0, checksumEnd);
      final checksum = _checksum(covered, settings.checksumType);
      if (settings.checksumLength == 1) {
        packet[checksumEnd] = checksum & 0xff;
      } else if (settings.checksumLength >= 2) {
        final little =
            settings.checksumType == BinaryChecksumType.sum16Le ||
            settings.checksumType == BinaryChecksumType.crc16Modbus;
        packet[checksumEnd] = little ? checksum & 0xff : (checksum >> 8) & 0xff;
        packet[checksumEnd + 1] = little
            ? (checksum >> 8) & 0xff
            : checksum & 0xff;
      }
    }
    return packet;
  }
}

void _writeValue(
  Uint8List packet,
  int offset,
  BinaryValueType type,
  Object value,
) {
  final number = value is num ? value : num.parse(value.toString());
  final byteData = ByteData.sublistView(packet);
  switch (type) {
    case BinaryValueType.uint8:
      packet[offset] = number.toInt();
    case BinaryValueType.int8:
      byteData.setInt8(offset, number.toInt());
    case BinaryValueType.uint16Le:
      byteData.setUint16(offset, number.toInt(), Endian.little);
    case BinaryValueType.uint16Be:
      byteData.setUint16(offset, number.toInt(), Endian.big);
    case BinaryValueType.int16Le:
      byteData.setInt16(offset, number.toInt(), Endian.little);
    case BinaryValueType.int16Be:
      byteData.setInt16(offset, number.toInt(), Endian.big);
    case BinaryValueType.uint32Le:
      byteData.setUint32(offset, number.toInt(), Endian.little);
    case BinaryValueType.uint32Be:
      byteData.setUint32(offset, number.toInt(), Endian.big);
    case BinaryValueType.int32Le:
      byteData.setInt32(offset, number.toInt(), Endian.little);
    case BinaryValueType.int32Be:
      byteData.setInt32(offset, number.toInt(), Endian.big);
    case BinaryValueType.float32Le:
      byteData.setFloat32(offset, number.toDouble(), Endian.little);
    case BinaryValueType.float32Be:
      byteData.setFloat32(offset, number.toDouble(), Endian.big);
    case BinaryValueType.float64Le:
      byteData.setFloat64(offset, number.toDouble(), Endian.little);
    case BinaryValueType.float64Be:
      byteData.setFloat64(offset, number.toDouble(), Endian.big);
  }
}

int _checksum(Uint8List bytes, BinaryChecksumType type) {
  switch (type) {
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
