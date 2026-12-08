import 'dart:typed_data';

class LineBufferedReader {
  LineBufferedReader({this.maxLineLength = 64 * 1024})
    : _buffer = BytesBuilder(copy: false);

  final int maxLineLength;
  BytesBuilder _buffer;

  List<Uint8List> add(Uint8List chunk) {
    final lines = <Uint8List>[];
    var start = 0;
    for (var index = 0; index < chunk.length; index++) {
      if (chunk[index] != 0x0a) {
        continue;
      }
      _buffer.add(chunk.sublist(start, index));
      final line = _buffer.takeBytes();
      _buffer = BytesBuilder(copy: false);
      if (line.length > maxLineLength) {
        throw FormatException('Incoming line exceeds $maxLineLength bytes.');
      }
      lines.add(_withoutCarriageReturn(line));
      start = index + 1;
    }
    if (start < chunk.length) {
      _buffer.add(chunk.sublist(start));
    }
    if (_buffer.length > maxLineLength) {
      _buffer = BytesBuilder(copy: false);
      throw FormatException('Incoming line exceeds $maxLineLength bytes.');
    }
    return lines;
  }

  Uint8List? finish() {
    if (_buffer.isEmpty) {
      return null;
    }
    final remainder = _withoutCarriageReturn(_buffer.takeBytes());
    _buffer = BytesBuilder(copy: false);
    return remainder;
  }

  Uint8List _withoutCarriageReturn(Uint8List bytes) =>
      bytes.isNotEmpty && bytes.last == 0x0d
          ? Uint8List.sublistView(bytes, 0, bytes.length - 1)
          : bytes;
}
