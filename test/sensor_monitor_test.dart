import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:maker_hub/features/projects/providers/project_providers.dart'
    show appDatabaseProvider;
import 'package:maker_hub/features/sensor_monitor/providers/sensor_monitor_providers.dart';

import 'support/test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('demo distance stream can be logged and appears in history', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final container = await pumpMakerHub(tester);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Ultrasonic demo');
    await tester.tap(find.text('Create project'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit project'));
    await tester.pumpAndSettle();
    final nameField = find.byType(TextFormField).at(3);
    final unitField = find.byType(TextFormField).at(4);
    await tester.enterText(nameField, 'distance_cm');
    await tester.enterText(unitField, 'cm');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sensor monitor'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Start demo data'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    final distanceChip = find.byKey(const Key('sensor-binding-distance_cm'));
    expect(distanceChip, findsOneWidget);
    expect(tester.widget<FilterChip>(distanceChip).selected, isTrue);
    expect(tester.widget<FilterChip>(distanceChip).onSelected, isNotNull);
    await tester.ensureVisible(distanceChip);
    await tester.tap(distanceChip);
    await tester.pump();
    expect(tester.widget<FilterChip>(distanceChip).selected, isFalse);
    await tester.tap(distanceChip);
    await tester.pump();
    expect(tester.widget<FilterChip>(distanceChip).selected, isTrue);

    await tester.tap(find.text('Start logging'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.tap(find.byTooltip('Stop demo data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop logging'));
    await tester.pumpAndSettle();

    expect(find.text('Past sessions (1)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sensor-session-history')));
    await tester.pumpAndSettle();
    expect(find.textContaining('distance_cm'), findsWidgets);
    expect(tester.takeException(), isNull);

    final projectRow = await container
        .read(appDatabaseProvider)
        .select(container.read(appDatabaseProvider).projectEntries)
        .getSingle();
    final projectPayload =
        jsonDecode(projectRow.payload) as Map<String, dynamic>;
    expect(projectPayload['sensorBindings'], ['distance_cm']);
    expect(projectPayload['sensorBindingsConfigured'], isTrue);
    final sessions = await container
        .read(sensorSessionRepositoryProvider)
        .findSessions(projectRow.id);
    final samples = await container
        .read(sensorSessionRepositoryProvider)
        .findSamples(sessions.single.id);
    expect(samples, isNotEmpty);
    expect(samples.length, lessThanOrEqualTo(5));
  });
}
