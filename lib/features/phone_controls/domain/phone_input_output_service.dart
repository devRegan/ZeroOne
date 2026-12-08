import 'phone_sensor.dart';

abstract interface class PhoneInputOutputService {
  Stream<PhoneSensorReading> watchSensor(PhoneSensorSource source);

  Future<String> listenForCommand({
    Duration timeout = const Duration(seconds: 6),
  });

  Future<void> stopListeningForCommand();

  Future<void> setFlashlight(bool enabled);

  Future<void> vibrate();

  Future<void> dispose();
}
