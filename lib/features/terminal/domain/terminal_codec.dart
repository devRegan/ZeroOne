import 'dart:convert';
import 'dart:typed_data';

enum TerminalDataMode { ascii, hex }

enum TerminalLineEnding {
  none('None', []),
  newline('NL', [0x0a]),
  carriageReturn('CR', [0x0d]),
  carriageReturnNewline('CR+NL', [0x0d, 0x0a]);

  const TerminalLineEnding(this.label, this.bytes);

  final String label;
  final List<int> bytes;
}

abstract final class TerminalCodec {
  static Uint8List encode(
    String text,
    TerminalDataMode mode,
    TerminalLineEnding lineEnding,
  ) {
    final payload = switch (mode) {
      TerminalDataMode.ascii => utf8.encode(text),
      TerminalDataMode.hex => _parseHex(text),
    };
    return Uint8List.fromList([...payload, ...lineEnding.bytes]);
  }

  static String decode(Uint8List bytes, TerminalDataMode mode) {
    return switch (mode) {
      TerminalDataMode.ascii => utf8.decode(bytes, allowMalformed: true),
      TerminalDataMode.hex =>
        bytes
            .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
            .join(' '),
    };
  }

  static Uint8List _parseHex(String text) {
    final normalized = text.replaceAll(RegExp(r'[\s,:-]'), '');
    if (normalized.isEmpty) return Uint8List(0);
    if (normalized.length.isOdd ||
        !RegExp(r'^[0-9a-fA-F]+$').hasMatch(normalized)) {
      throw const FormatException(
        'Enter complete hexadecimal bytes, for example: 48 69 0A.',
      );
    }
    return Uint8List.fromList([
      for (var index = 0; index < normalized.length; index += 2)
        int.parse(normalized.substring(index, index + 2), radix: 16),
    ]);
  }
}
