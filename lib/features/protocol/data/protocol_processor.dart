import 'dart:async';
import 'dart:typed_data';

import '../domain/parsed_data.dart';
import '../domain/protocol_settings.dart';
import 'protocol_parser.dart';

class ProtocolProcessor {
  ProtocolProcessor(ProtocolSettings settings)
    : _parser = const ProtocolParserFactory().create(settings);

  final ParsedDataParser _parser;
  final StreamController<ParsedDataValue> _values =
      StreamController<ParsedDataValue>.broadcast();
  final StreamController<Uint8List> _bytes =
      StreamController<Uint8List>.broadcast(sync: true);

  Stream<ParsedDataValue> get stream => _values.stream;
  Stream<Uint8List> get bytesStream => _bytes.stream;

  void add(Uint8List chunk) {
    final copy = Uint8List.fromList(chunk);
    _bytes.add(copy);
    for (final value in _parser.add(copy)) {
      _values.add(value);
    }
  }

  void finish() {
    for (final value in _parser.finish()) {
      _values.add(value);
    }
  }

  void reset() => _parser.reset();

  Future<void> dispose() async {
    await Future.wait([_values.close(), _bytes.close()]);
  }
}
