import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/connections/data/line_buffered_reader.dart';

void main() {
  test('buffers partial chunks and emits CRLF-delimited lines', () {
    final reader = LineBufferedReader();

    expect(reader.add(Uint8List.fromList([104, 101])), isEmpty);
    expect(
      reader
          .add(Uint8List.fromList([108, 108, 111, 13, 10, 120]))
          .map(utf8.decode),
      ['hello'],
    );
    expect(utf8.decode(reader.finish()!), 'x');
  });

  test('rejects lines larger than the configured buffer limit', () {
    final reader = LineBufferedReader(maxLineLength: 3);

    expect(
      () => reader.add(Uint8List.fromList([97, 98, 99, 100, 10])),
      throwsFormatException,
    );
  });
}
