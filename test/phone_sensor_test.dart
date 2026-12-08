import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'package:maker_hub/core/navigation/app_route_observer.dart';
import 'package:maker_hub/features/phone_controls/domain/phone_input_output_service.dart';
import 'package:maker_hub/features/phone_controls/domain/phone_sensor.dart';
import 'package:maker_hub/features/phone_controls/presentation/phone_sensor_widget.dart';
import 'package:maker_hub/features/phone_controls/providers/phone_input_output_providers.dart';
import 'package:maker_hub/features/project_dashboard/presentation/dashboard_widget_settings_sheet.dart';
import 'package:maker_hub/features/projects/domain/models/dashboard_layout.dart';

void main() {
  test(
    'tilt mapping applies calibration, dead zone, sensitivity, and inversion',
    () {
      final values = phoneSensorCommandVariables(
        source: PhoneSensorSource.tilt,
        reading: const PhoneSensorReading(x: 0.6, y: -0.5),
        baselineX: 0.2,
        baselineY: 0,
        deadZone: 0.2,
        sensitivity: 1.5,
        invertX: true,
        invertY: false,
      );

      expect(values['x'], closeTo(-0.5, 0.001));
      expect(values['y'], closeTo(-0.6875, 0.001));
    },
  );

  test('location and microphone readings map to command variables', () {
    final location = phoneSensorCommandVariables(
      source: PhoneSensorSource.location,
      reading: const PhoneSensorReading(
        latitude: 23.7,
        longitude: 90.4,
        altitude: 12,
        accuracy: 3,
      ),
      baselineX: 0,
      baselineY: 0,
      deadZone: 0,
      sensitivity: 1,
      invertX: false,
      invertY: false,
    );
    final microphone = phoneSensorCommandVariables(
      source: PhoneSensorSource.microphone,
      reading: const PhoneSensorReading(level: 1.5),
      baselineX: 0,
      baselineY: 0,
      deadZone: 0,
      sensitivity: 1,
      invertX: false,
      invertY: false,
    );

    expect(location['latitude'], 23.7);
    expect(location['longitude'], 90.4);
    expect(microphone['value'], 1);
  });

  test('phone sensor options persist with dashboard widget configuration', () {
    const config = DashboardWidgetConfig(
      id: 'phone-input',
      type: 'phoneSensor',
      phoneSensorSource: 'location',
      sensitivity: 1.8,
      invertX: true,
      invertY: true,
      voiceCommandMappings: {'stop': 'STOP\n'},
    );

    expect(DashboardWidgetConfig.fromJson(config.toJson()), config);
  });

  testWidgets(
    'phone sensor streams while visible and sends stop on route cover',
    (tester) async {
      final previousInterval =
          VisibilityDetectorController.instance.updateInterval;
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      addTearDown(
        () => VisibilityDetectorController.instance.updateInterval =
            previousInterval,
      );
      final service = _FakePhoneInputOutputService();
      final commands = <(DashboardWidgetConfig, Map<String, Object?>)>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            phoneInputOutputServiceFactoryProvider.overrideWithValue(
              () => service,
            ),
          ],
          child: MaterialApp(
            navigatorObservers: [appRouteObserver],
            home: Scaffold(
              body: SizedBox(
                height: 280,
                child: PhoneSensorWidget(
                  config: const DashboardWidgetConfig(
                    id: 'tilt',
                    type: 'phoneSensor',
                    commandTemplate: 'DRIVE {x},{y}\n',
                    stopCommandTemplate: 'STOP\n',
                    deadZone: 0,
                    rateLimitMs: 0,
                    voiceCommandMappings: {'forward': 'DRIVE 0,1\n'},
                  ),
                  onCommand: (config, variables) async {
                    commands.add((config, variables));
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(service.activeListeners, 1);
      service.readings.add(const PhoneSensorReading(x: 0.6, y: -0.4));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(commands, isEmpty);
      await tester.tap(find.text('Calibrate neutral'));
      await tester.pump();
      expect(commands.last.$2['x'], 0);
      expect(commands.last.$2['y'], 0);
      service.readings.add(const PhoneSensorReading(x: 0.8, y: -0.4));
      await tester.pump();
      expect(commands.last.$2['x'], closeTo(0.2, 0.001));
      expect(commands.last.$2['y'], 0);

      await tester.tap(find.byTooltip('Voice command'));
      await tester.pump();
      expect(commands.last.$1.commandTemplate, 'DRIVE 0,1\n');

      unawaited(
        Navigator.of(tester.element(find.byType(PhoneSensorWidget)))
            .push(MaterialPageRoute<void>(builder: (_) => const Scaffold())),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(service.activeListeners, 0);
      expect(commands.last.$1.commandTemplate, 'STOP\n');

      await Navigator.of(tester.element(find.byType(Scaffold).last)).maybePop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(service.activeListeners, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(service.activeListeners, 0);
      await service.dispose();
    },
  );

  testWidgets('phone sensor does not subscribe while scrolled off screen', (
    tester,
  ) async {
    final previousInterval =
        VisibilityDetectorController.instance.updateInterval;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    addTearDown(
      () => VisibilityDetectorController.instance.updateInterval =
          previousInterval,
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 600);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final scrollController = ScrollController();
    final service = _FakePhoneInputOutputService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          phoneInputOutputServiceFactoryProvider.overrideWithValue(
            () => service,
          ),
        ],
        child: MaterialApp(
          navigatorObservers: [appRouteObserver],
          home: Scaffold(
            body: ListView(
              controller: scrollController,
              children: [
                const SizedBox(height: 650),
                SizedBox(
                  height: 280,
                  child: PhoneSensorWidget(
                    config: const DashboardWidgetConfig(
                      id: 'off-screen',
                      type: 'phoneSensor',
                    ),
                    onCommand: (_, _) async {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(service.activeListeners, 0);

    scrollController.jumpTo(scrollController.position.maxScrollExtent);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(service.activeListeners, 1);

    scrollController.jumpTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(service.activeListeners, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    scrollController.dispose();
    await service.dispose();
  });

  testWidgets('phone sensor settings select GPS and update its command', (
    tester,
  ) async {
    final previousInterval =
        VisibilityDetectorController.instance.updateInterval;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    addTearDown(
      () => VisibilityDetectorController.instance.updateInterval =
          previousInterval,
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    DashboardWidgetConfig? saved;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () async {
                  saved = await showModalBottomSheet<DashboardWidgetConfig>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const DashboardWidgetSettingsSheet(
                      config: DashboardWidgetConfig(
                        id: 'phone-settings',
                        type: 'phoneSensor',
                        commandTemplate: 'DRIVE {x},{y}\n',
                        stopCommandTemplate: 'STOP\n',
                      ),
                      value: null,
                    ),
                  );
                },
                child: const Text('Open settings'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('phone-sensor-source-tilt')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GPS location').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save widget'));
    await tester.pumpAndSettle();

    expect(saved?.phoneSensorSource, 'location');
    expect(saved?.commandTemplate, 'GPS {latitude},{longitude}\n');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

class _FakePhoneInputOutputService implements PhoneInputOutputService {
  int activeListeners = 0;
  late final StreamController<PhoneSensorReading> readings =
      StreamController<PhoneSensorReading>.broadcast(
        onListen: () => activeListeners++,
        onCancel: () => activeListeners--,
      );

  @override
  Stream<PhoneSensorReading> watchSensor(PhoneSensorSource source) =>
      readings.stream;

  @override
  Future<String> listenForCommand({
    Duration timeout = const Duration(seconds: 6),
  }) async => 'forward';

  @override
  Future<void> stopListeningForCommand() async {}

  @override
  Future<void> setFlashlight(bool enabled) async {}

  @override
  Future<void> vibrate() async {}

  @override
  Future<void> dispose() async {
    await readings.close();
  }
}
