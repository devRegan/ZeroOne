class ParsedDataValue {
  const ParsedDataValue({
    required this.name,
    required this.value,
    this.unit = '',
    required this.timestamp,
  });

  final String name;
  final Object value;
  final String unit;
  final DateTime timestamp;
}
