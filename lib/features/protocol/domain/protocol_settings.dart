import 'dart:typed_data';

enum ProtocolParserType { line, keyValue, csv, jsonLines, binary }

enum BinaryValueType {
  uint8,
  int8,
  uint16Le,
  uint16Be,
  int16Le,
  int16Be,
  uint32Le,
  uint32Be,
  int32Le,
  int32Be,
  float32Le,
  float32Be,
  float64Le,
  float64Be,
}

enum BinaryChecksumType { none, sum8, sum16Le, sum16Be, crc16Modbus }

class BinaryFieldConfig {
  const BinaryFieldConfig({
    required this.name,
    this.unit = '',
    required this.offset,
    required this.type,
  });

  final String name;
  final String unit;
  final int offset;
  final BinaryValueType type;

  Map<String, dynamic> toJson() => {
    'name': name,
    'unit': unit,
    'offset': offset,
    'type': type.name,
  };

  factory BinaryFieldConfig.fromJson(Map<String, dynamic> json) =>
      BinaryFieldConfig(
        name: json['name'] as String,
        unit: json['unit'] as String? ?? '',
        offset: json['offset'] as int,
        type: BinaryValueType.values.byName(json['type'] as String),
      );
}

class BinaryPacketSettings {
  const BinaryPacketSettings({
    this.headerHex = '',
    this.payloadLength = 0,
    this.checksumType = BinaryChecksumType.sum8,
    this.checksumLength = 1,
    this.fields = const [],
  });

  final String headerHex;
  final int payloadLength;
  final BinaryChecksumType checksumType;
  final int checksumLength;
  final List<BinaryFieldConfig> fields;

  Uint8List get header => _hexToBytes(headerHex);

  bool get hasSupportedChecksumLength => switch (checksumType) {
    BinaryChecksumType.none => checksumLength == 0,
    BinaryChecksumType.sum8 => checksumLength == 1,
    BinaryChecksumType.sum16Le ||
    BinaryChecksumType.sum16Be ||
    BinaryChecksumType.crc16Modbus =>
      checksumLength == 1 || checksumLength == 2,
  };

  void validateChecksumLength() {
    if (!hasSupportedChecksumLength) {
      throw ArgumentError.value(
        checksumLength,
        'checksumLength',
        'Unsupported length for ${checksumType.name}.',
      );
    }
  }

  Map<String, dynamic> toJson() => {
    'headerHex': headerHex,
    'payloadLength': payloadLength,
    'checksumType': checksumType.name,
    'checksumLength': checksumLength,
    'fields': fields.map((field) => field.toJson()).toList(),
  };

  factory BinaryPacketSettings.fromJson(Map<String, dynamic> json) =>
      BinaryPacketSettings(
        headerHex: json['headerHex'] as String? ?? '',
        payloadLength: json['payloadLength'] as int? ?? 0,
        checksumType: BinaryChecksumType.values.byName(
          json['checksumType'] as String? ?? 'none',
        ),
        checksumLength: json['checksumLength'] as int? ?? 0,
        fields: (json['fields'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map(
              (field) =>
                  BinaryFieldConfig.fromJson(Map<String, dynamic>.from(field)),
            )
            .toList(),
      );
}

class ProtocolSettings {
  const ProtocolSettings({
    this.parserType = ProtocolParserType.line,
    this.lineName = 'value',
    this.lineUnit = '',
    this.keyValueSeparator = ':',
    this.keyValueUnits = const {},
    this.csvHeaders = const [],
    this.csvUnits = const [],
    this.jsonUnits = const {},
    this.binary = const BinaryPacketSettings(),
  });

  final ProtocolParserType parserType;
  final String lineName;
  final String lineUnit;
  final String keyValueSeparator;
  final Map<String, String> keyValueUnits;
  final List<String> csvHeaders;
  final List<String> csvUnits;
  final Map<String, String> jsonUnits;
  final BinaryPacketSettings binary;

  Map<String, dynamic> toJson() => {
    'parserType': parserType.name,
    'lineName': lineName,
    'lineUnit': lineUnit,
    'keyValueSeparator': keyValueSeparator,
    'keyValueUnits': keyValueUnits,
    'csvHeaders': csvHeaders,
    'csvUnits': csvUnits,
    'jsonUnits': jsonUnits,
    'binary': binary.toJson(),
  };

  factory ProtocolSettings.fromJson(Map<String, dynamic> json) =>
      ProtocolSettings(
        parserType: ProtocolParserType.values.byName(
          json['parserType'] as String? ?? 'line',
        ),
        lineName: json['lineName'] as String? ?? 'value',
        lineUnit: json['lineUnit'] as String? ?? '',
        keyValueSeparator: json['keyValueSeparator'] as String? ?? ':',
        keyValueUnits: Map<String, String>.from(
          json['keyValueUnits'] as Map? ?? const {},
        ),
        csvHeaders: (json['csvHeaders'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(),
        csvUnits: (json['csvUnits'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(),
        jsonUnits: Map<String, String>.from(
          json['jsonUnits'] as Map? ?? const {},
        ),
        binary: json['binary'] is Map
            ? BinaryPacketSettings.fromJson(
                Map<String, dynamic>.from(json['binary'] as Map),
              )
            : const BinaryPacketSettings(),
      );
}

Uint8List _hexToBytes(String hex) {
  final normalized = hex.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
  if (normalized.length.isOdd) {
    throw FormatException('Hex header must contain complete bytes.');
  }
  return Uint8List.fromList([
    for (var i = 0; i < normalized.length; i += 2)
      int.parse(normalized.substring(i, i + 2), radix: 16),
  ]);
}
