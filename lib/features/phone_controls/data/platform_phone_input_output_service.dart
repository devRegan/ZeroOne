import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:torch_light/torch_light.dart';
import 'package:vibration/vibration.dart';

import '../domain/phone_input_output_service.dart';
import '../domain/phone_sensor.dart';

class PlatformPhoneInputOutputService implements PhoneInputOutputService {
  final SpeechToText _speech = SpeechToText();
  bool _speechInitialized = false;
  bool _torchEnabled = false;
  Completer<String>? _activeSpeechResult;

  @override
  Stream<PhoneSensorReading> watchSensor(PhoneSensorSource source) =>
      switch (source) {
        PhoneSensorSource.tilt => _tiltStream(),
        PhoneSensorSource.location => _locationStream(),
        PhoneSensorSource.microphone => _microphoneStream(),
      };

  Stream<PhoneSensorReading> _tiltStream() {
    late final StreamController<PhoneSensorReading> controller;
    StreamSubscription<AccelerometerEvent>? accelerometerSubscription;
    StreamSubscription<GyroscopeEvent>? gyroscopeSubscription;
    var roll = 0.0;
    var pitch = 0.0;
    var accelerometerRoll = 0.0;
    var accelerometerPitch = 0.0;
    DateTime? lastGyroscopeEvent;

    void emit() {
      if (!controller.isClosed) {
        controller.add(
          PhoneSensorReading(
            x: (roll / 45).clamp(-1.0, 1.0).toDouble(),
            y: (pitch / 45).clamp(-1.0, 1.0).toDouble(),
          ),
        );
      }
    }

    controller = StreamController<PhoneSensorReading>(
      onListen: () {
        accelerometerSubscription =
            accelerometerEventStream(
              samplingPeriod: SensorInterval.gameInterval,
            ).listen((event) {
              accelerometerRoll = math.atan2(event.y, event.z) * 180 / math.pi;
              accelerometerPitch =
                  math.atan2(
                    -event.x,
                    math.sqrt(event.y * event.y + event.z * event.z),
                  ) *
                  180 /
                  math.pi;
              roll = roll * 0.96 + accelerometerRoll * 0.04;
              pitch = pitch * 0.96 + accelerometerPitch * 0.04;
              emit();
            }, onError: controller.addError);
        gyroscopeSubscription =
            gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval)
                .listen((event) {
                  final now = DateTime.now();
                  final previous = lastGyroscopeEvent;
                  lastGyroscopeEvent = now;
                  if (previous != null) {
                    final seconds =
                        now.difference(previous).inMicroseconds / 1000000;
                    if (seconds > 0 && seconds < 0.25) {
                      roll = roll + event.x * seconds * 180 / math.pi;
                      pitch = pitch + event.y * seconds * 180 / math.pi;
                      roll = roll * 0.98 + accelerometerRoll * 0.02;
                      pitch = pitch * 0.98 + accelerometerPitch * 0.02;
                      emit();
                    }
                  }
                }, onError: controller.addError);
      },
      onCancel: () async {
        await accelerometerSubscription?.cancel();
        await gyroscopeSubscription?.cancel();
      },
    );
    return controller.stream;
  }

  Stream<PhoneSensorReading> _locationStream() async* {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw StateError('Location permission was denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw StateError(
        'Location permission is permanently denied. Enable it in system settings.',
      );
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Enable location services to send GPS coordinates.');
    }
    await for (final position in Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2,
      ),
    )) {
      yield PhoneSensorReading(
        latitude: position.latitude,
        longitude: position.longitude,
        altitude: position.altitude,
        accuracy: position.accuracy,
      );
    }
  }

  Stream<PhoneSensorReading> _microphoneStream() async* {
    final recorder = AudioRecorder();
    var started = false;
    try {
      if (!await recorder.hasPermission()) {
        throw StateError('Microphone permission was denied.');
      }
      final samples = await recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );
      started = true;
      await for (final bytes in samples) {
        yield PhoneSensorReading(level: _rmsLevel(bytes));
      }
    } finally {
      if (started) await recorder.stop();
      await recorder.dispose();
    }
  }

  double _rmsLevel(Uint8List bytes) {
    final sampleCount = bytes.length ~/ 2;
    if (sampleCount == 0) return 0;
    final data = ByteData.sublistView(bytes);
    var sumSquares = 0.0;
    for (var index = 0; index < sampleCount; index++) {
      final sample = data.getInt16(index * 2, Endian.little) / 32768;
      sumSquares += sample * sample;
    }
    return (math.sqrt(sumSquares / sampleCount) * 4).clamp(0.0, 1.0);
  }

  @override
  Future<String> listenForCommand({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    final permission = await Permission.microphone.request();
    if (!permission.isGranted) {
      throw StateError('Microphone permission is required for voice commands.');
    }
    if (!_speechInitialized) {
      _speechInitialized = await _speech.initialize();
    }
    if (!_speechInitialized) {
      throw StateError('No speech recognition service is available.');
    }

    final result = Completer<String>();
    _activeSpeechResult = result;
    final timer = Timer(timeout, () {
      if (!result.isCompleted) {
        result.completeError(TimeoutException('No voice command was heard.'));
        unawaited(_speech.stop());
      }
    });
    try {
      await _speech.listen(
        onResult: (recognition) {
          if (recognition.finalResult && !result.isCompleted) {
            result.complete(recognition.recognizedWords.trim());
          }
        },
        listenOptions: SpeechListenOptions(
          partialResults: false,
          listenFor: timeout,
          pauseFor: const Duration(seconds: 2),
          listenMode: ListenMode.confirmation,
        ),
      );
      if (!_speech.isListening) {
        throw StateError('Speech recognition could not start.');
      }
      final transcript = await result.future;
      if (transcript.isEmpty) {
        throw StateError('No speech was recognized.');
      }
      return transcript;
    } finally {
      timer.cancel();
      if (identical(_activeSpeechResult, result)) {
        _activeSpeechResult = null;
      }
      if (_speech.isListening) await _speech.stop();
    }
  }

  @override
  Future<void> stopListeningForCommand() async {
    if (_speech.isListening) await _speech.cancel();
    final result = _activeSpeechResult;
    if (result != null && !result.isCompleted) result.complete('');
  }

  @override
  Future<void> setFlashlight(bool enabled) async {
    if (enabled) {
      final permission = await Permission.camera.request();
      if (!permission.isGranted) {
        throw StateError(
          'Camera permission is required to use the flashlight.',
        );
      }
      if (!await TorchLight.isTorchAvailable()) {
        throw StateError('This device does not have a flashlight.');
      }
      await TorchLight.enableTorch();
    } else {
      await TorchLight.disableTorch();
    }
    _torchEnabled = enabled;
  }

  @override
  Future<void> vibrate() async {
    if (!await Vibration.hasVibrator()) {
      throw StateError('This device does not have a vibrator.');
    }
    await Vibration.vibrate(duration: 120, amplitude: 180);
  }

  @override
  Future<void> dispose() async {
    await stopListeningForCommand();
    if (_torchEnabled) await TorchLight.disableTorch();
  }
}
