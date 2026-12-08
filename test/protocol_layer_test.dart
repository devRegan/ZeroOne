import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/connections/data/mock_connection.dart';
import 'package:maker_hub/features/protocol/data/command_builder.dart';
import 'package:maker_hub/features/protocol/data/protocol_parser.dart';
import 'package:maker_hub/features/protocol/data/protocol_processor.dart';
import 'package:maker_hub/features/protocol/domain/protocol_settings.dart';

void main() {
  test('line parser handles CRLF, partial data, and malformed values', () {
    final parser = LineDataParser(
      const ProtocolSettings(
        parserType: ProtocolParserType.line,
        lineName: 'temperature',
        lineUnit: 'C',
      ),
    );

    expect(parser.add(Uint8List.fromList(utf8.encode('25.4\r'))), isEmpty);
    final values = parser.add(
      Uint8List.fromList(utf8.encode('\nnot-a-number\n')),
    );
    expect(values, hasLength(1));
    expect(values.single.name, 'temperature');
    expect(values.single.value, 25.4);
    expect(values.single.unit, 'C');
  });

  test('key:value parser emits named values and ignores malformed lines', () {
    final parser = KeyValueDataParser(
      const ProtocolSettings(
        parserType: ProtocolParserType.keyValue,
        keyValueSeparator: ':',
        keyValueUnits: {'dist': 'cm'},
      ),
    );

    final values = parser.add(
      Uint8List.fromList(utf8.encode('bad-line\ndist:25.4\nspeed:40\n')),
    );

    expect(values.map((value) => value.name), ['dist', 'speed']);
    expect(values.first.value, 25.4);
    expect(values.first.unit, 'cm');
  });

  test('CSV parser uses configured headers and units', () {
    final parser = CsvDataParser(
      const ProtocolSettings(
        parserType: ProtocolParserType.csv,
        csvHeaders: ['t', 'h', 'd'],
        csvUnits: ['C', '%', 'cm'],
      ),
    );

    final values = parser.add(
      Uint8List.fromList(utf8.encode('21.5,68,1.2\nbad,row\n')),
    );

    expect(values.map((value) => value.name), ['t', 'h', 'd']);
    expect(values.map((value) => value.value), [21.5, 68, 1.2]);
  });

  test('JSON-lines parser flattens scalar object fields', () {
    final parser = JsonLinesDataParser(
      const ProtocolSettings(
        parserType: ProtocolParserType.jsonLines,
        jsonUnits: {'temperature': 'C'},
      ),
    );

    final values = parser.add(
      Uint8List.fromList(
        utf8.encode(
          '{bad}\n{"temperature":23.5,"enabled":true,"nested":{"x":1}}\n',
        ),
      ),
    );

    expect(values.map((value) => value.name), ['temperature', 'enabled']);
    expect(values.first.value, 23.5);
    expect(values.first.unit, 'C');
  });

  test('fixed binary parser handles partial packets, fields, and checksum', () {
    const settings = ProtocolSettings(
      parserType: ProtocolParserType.binary,
      binary: BinaryPacketSettings(
        headerHex: 'AA55',
        payloadLength: 3,
        checksumType: BinaryChecksumType.sum8,
        checksumLength: 1,
        fields: [
          BinaryFieldConfig(
            name: 'speed',
            unit: 'rpm',
            offset: 0,
            type: BinaryValueType.uint16Be,
          ),
          BinaryFieldConfig(
            name: 'temperature',
            unit: 'C',
            offset: 2,
            type: BinaryValueType.int8,
          ),
        ],
      ),
    );
    final parser = FixedBinaryDataParser(settings);
    final packet = Uint8List.fromList([0xaa, 0x55, 0x01, 0xf4, 0xf3, 0xe7]);

    expect(parser.add(Uint8List.sublistView(packet, 0, 3)), isEmpty);
    final values = parser.add(Uint8List.sublistView(packet, 3));

    expect(values.map((value) => value.name), ['speed', 'temperature']);
    expect(values.first.value, 500);
    expect(values.first.unit, 'rpm');
    expect(values.last.value, -13);
  });

  test('fixed binary parser rejects malformed checksum', () {
    const settings = ProtocolSettings(
      parserType: ProtocolParserType.binary,
      binary: BinaryPacketSettings(
        headerHex: 'AA55',
        payloadLength: 1,
        checksumType: BinaryChecksumType.sum8,
        checksumLength: 1,
        fields: [
          BinaryFieldConfig(
            name: 'value',
            offset: 0,
            type: BinaryValueType.uint8,
          ),
        ],
      ),
    );
    final parser = FixedBinaryDataParser(settings);

    expect(parser.add(Uint8List.fromList([0xaa, 0x55, 42, 0x00])), isEmpty);
  });

  test('fixed binary parser enforces configured checksum byte order', () {
    const settings = ProtocolSettings(
      parserType: ProtocolParserType.binary,
      binary: BinaryPacketSettings(
        payloadLength: 1,
        checksumType: BinaryChecksumType.sum16Le,
        checksumLength: 2,
        fields: [
          BinaryFieldConfig(
            name: 'value',
            offset: 0,
            type: BinaryValueType.uint8,
          ),
        ],
      ),
    );

    expect(
      FixedBinaryDataParser(settings).add(Uint8List.fromList([1, 1, 0])),
      hasLength(1),
    );
    expect(
      FixedBinaryDataParser(settings).add(Uint8List.fromList([1, 0, 1])),
      isEmpty,
    );
  });

  test('template, JSON, and binary command builders produce bytes', () {
    const template = TemplateCommandBuilder('M{speed},{dir}\n');
    expect(
      template.build({'speed': 80, 'dir': -1}),
      Uint8List.fromList(utf8.encode('M80,-1\n')),
    );

    expect(
      const JsonCommandBuilder().build({'led': true, 'level': 3}),
      Uint8List.fromList(utf8.encode('{"led":true,"level":3}')),
    );

    const binary = BinaryFrameCommandBuilder(
      BinaryPacketSettings(
        headerHex: 'AA55',
        payloadLength: 2,
        checksumType: BinaryChecksumType.sum8,
        checksumLength: 1,
        fields: [
          BinaryFieldConfig(
            name: 'speed',
            offset: 0,
            type: BinaryValueType.uint16Be,
          ),
        ],
      ),
    );
    expect(
      binary.build({'speed': 500}),
      Uint8List.fromList([0xaa, 0x55, 0x01, 0xf4, 0xf4]),
    );
  });

  test(
    'binary builder uses Modbus CRC byte order and rejects unsupported size',
    () {
      const settings = BinaryPacketSettings(
        payloadLength: 9,
        checksumType: BinaryChecksumType.crc16Modbus,
        checksumLength: 2,
        fields: [
          BinaryFieldConfig(name: 'b0', offset: 0, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b1', offset: 1, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b2', offset: 2, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b3', offset: 3, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b4', offset: 4, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b5', offset: 5, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b6', offset: 6, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b7', offset: 7, type: BinaryValueType.uint8),
          BinaryFieldConfig(name: 'b8', offset: 8, type: BinaryValueType.uint8),
        ],
      );
      final variables = {
        for (var index = 0; index < 9; index++)
          'b$index': '123456789'.codeUnitAt(index),
      };

      final packet = const BinaryFrameCommandBuilder(settings).build(variables);
      expect(packet.sublist(9), [0x37, 0x4b]);
      expect(
        () => const BinaryFrameCommandBuilder(
          BinaryPacketSettings(
            payloadLength: 1,
            checksumType: BinaryChecksumType.sum8,
            checksumLength: 3,
          ),
        ).build(const {}),
        throwsArgumentError,
      );
    },
  );

  test(
    'MockConnection can feed different formats into parsed data stream',
    () async {
      const settings = ProtocolSettings(
        parserType: ProtocolParserType.keyValue,
        keyValueUnits: {'dist': 'cm'},
      );
      final processor = ProtocolProcessor(settings);
      final connection = MockConnection(
        connectionDelay: Duration.zero,
        sensorInterval: const Duration(days: 1),
      );
      final values = <dynamic>[];
      final subscription = processor.stream.listen(values.add);

      await connection.connect();
      final incomingSubscription = connection.incoming.listen(processor.add);
      connection.simulateIncoming(
        Uint8List.fromList(utf8.encode('dist:25.4\n')),
      );
      await Future<void>.delayed(Duration.zero);

      expect(values, hasLength(1));
      expect(values.single.name, 'dist');
      expect(values.single.value, 25.4);
      expect(values.single.unit, 'cm');

      await incomingSubscription.cancel();
      await subscription.cancel();
      await processor.dispose();
      await connection.disconnect();
    },
  );
}
