import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/terminal/domain/terminal_codec.dart';

void main() {
  test('ASCII sends UTF-8 bytes with the selected line ending', () {
    expect(
      TerminalCodec.encode(
        'ping',
        TerminalDataMode.ascii,
        TerminalLineEnding.carriageReturnNewline,
      ),
      [...utf8.encode('ping'), 0x0d, 0x0a],
    );
    expect(
      TerminalCodec.encode(
        'x',
        TerminalDataMode.ascii,
        TerminalLineEnding.none,
      ),
      utf8.encode('x'),
    );
  });

  test('HEX input accepts common separators and validates whole bytes', () {
    expect(
      TerminalCodec.encode(
        '48:69 0a',
        TerminalDataMode.hex,
        TerminalLineEnding.none,
      ),
      [0x48, 0x69, 0x0a],
    );
    expect(
      () => TerminalCodec.encode(
        'F',
        TerminalDataMode.hex,
        TerminalLineEnding.none,
      ),
      throwsFormatException,
    );
    expect(
      () => TerminalCodec.encode(
        'GG',
        TerminalDataMode.hex,
        TerminalLineEnding.none,
      ),
      throwsFormatException,
    );
  });

  test('console output can be displayed as ASCII or HEX', () {
    final bytes = TerminalCodec.encode(
      'Hi',
      TerminalDataMode.ascii,
      TerminalLineEnding.newline,
    );

    expect(TerminalCodec.decode(bytes, TerminalDataMode.ascii), 'Hi\n');
    expect(TerminalCodec.decode(bytes, TerminalDataMode.hex), '48 69 0A');
  });
}
