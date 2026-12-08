import 'package:freezed_annotation/freezed_annotation.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum BoardType { arduino, esp32, esp8266, other }

extension BoardTypeLabel on BoardType {
  String get label => switch (this) {
    BoardType.arduino => 'Arduino',
    BoardType.esp32 => 'ESP32',
    BoardType.esp8266 => 'ESP8266',
    BoardType.other => 'Other',
  };
}
