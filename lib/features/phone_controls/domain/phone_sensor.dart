enum PhoneSensorSource {
  tilt,
  location,
  microphone;

  static PhoneSensorSource fromName(String value) => switch (value) {
    'location' => PhoneSensorSource.location,
    'microphone' => PhoneSensorSource.microphone,
    _ => PhoneSensorSource.tilt,
  };

  String get defaultCommandTemplate => switch (this) {
    PhoneSensorSource.tilt => 'DRIVE {x},{y}\n',
    PhoneSensorSource.location => 'GPS {latitude},{longitude}\n',
    PhoneSensorSource.microphone => 'MIC {value}\n',
  };
}

class PhoneSensorReading {
  const PhoneSensorReading({
    this.x = 0,
    this.y = 0,
    this.z = 0,
    this.level = 0,
    this.latitude,
    this.longitude,
    this.altitude,
    this.accuracy,
  });

  final double x;
  final double y;
  final double z;
  final double level;
  final double? latitude;
  final double? longitude;
  final double? altitude;
  final double? accuracy;
}

Map<String, Object?> phoneSensorCommandVariables({
  required PhoneSensorSource source,
  required PhoneSensorReading reading,
  required double baselineX,
  required double baselineY,
  required double deadZone,
  required double sensitivity,
  required bool invertX,
  required bool invertY,
}) {
  switch (source) {
    case PhoneSensorSource.tilt:
      final x = _normalizeTilt(
        reading.x - baselineX,
        deadZone: deadZone,
        sensitivity: sensitivity,
        inverted: invertX,
      );
      final y = _normalizeTilt(
        reading.y - baselineY,
        deadZone: deadZone,
        sensitivity: sensitivity,
        inverted: invertY,
      );
      return {'x': x, 'y': y, 'z': reading.z, 'value': y};
    case PhoneSensorSource.location:
      final latitude = reading.latitude;
      final longitude = reading.longitude;
      if (latitude == null || longitude == null) {
        return const {};
      }
      return {
        'latitude': latitude,
        'longitude': longitude,
        'altitude': reading.altitude ?? 0,
        'accuracy': reading.accuracy ?? 0,
        'value': latitude,
      };
    case PhoneSensorSource.microphone:
      final level = reading.level.clamp(0.0, 1.0).toDouble();
      return {'level': level, 'value': level};
  }
}

double _normalizeTilt(
  double value, {
  required double deadZone,
  required double sensitivity,
  required bool inverted,
}) {
  final zone = deadZone.clamp(0.0, 0.99).toDouble();
  final scaled = (value * sensitivity).clamp(-1.0, 1.0).toDouble();
  final magnitude = scaled.abs();
  if (magnitude <= zone) return 0;
  final normalized = (magnitude - zone) / (1 - zone);
  final sign = (scaled.isNegative ? -1 : 1) * (inverted ? -1 : 1);
  return (normalized * sign).clamp(-1.0, 1.0).toDouble();
}
