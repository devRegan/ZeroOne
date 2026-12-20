import 'package:flutter/services.dart';

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:maker_hub/core/widgets/maker_hub_scaffold.dart';

import 'support/test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('projects can be created and opened in the dashboard', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(tester);
    expect(find.text('No projects yet'), findsOneWidget);
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Workshop sensor');
    await tester.tap(find.text('Create project'));
    await tester.pumpAndSettle();

    expect(find.text('Workshop sensor'), findsWidgets);
    expect(find.byKey(const Key('dashboard-emergency-stop')), findsOneWidget);
    expect(
      find.byKey(const Key('landscape-orientation-switch')),
      findsOneWidget,
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.tap(find.byKey(const Key('landscape-orientation-switch')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const Key('landscape-orientation-switch')),
          )
          .value,
      isTrue,
    );
  });

  testWidgets('first launch shows the onboarding dialog without errors', (
    tester,
  ) async {
    await pumpMakerHub(tester, onboardingCompleted: false);

    expect(find.byKey(const Key('onboarding-dialog')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('project form fits a phone-width viewport', (tester) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1440, 3168);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(tester);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom navigation opens every primary screen', (tester) async {
    await pumpMakerHub(tester);
    expect(
      tester
          .widget<NavigationBar>(find.byType(NavigationBar).last)
          .animationDuration,
      greaterThan(Duration.zero),
    );

    const destinations = <({String label, String screenTitle})>[
      (label: 'Projects', screenTitle: 'Projects'),
      (label: 'Connect', screenTitle: 'Connections'),
      (label: 'Camera', screenTitle: 'Camera'),
      (label: 'Code', screenTitle: 'Code Library'),
      (label: 'Settings', screenTitle: 'Settings'),
    ];

    for (final destination in destinations) {
      await tester.tap(find.text(destination.label).last);
      await tester.pumpAndSettle();
      expect(find.text(destination.screenTitle), findsWidgets);
    }
  });

  testWidgets('wide layouts use a navigation rail instead of a bottom bar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      const MaterialApp(
        home: MakerHubScaffold(
          title: 'Wide layout',
          selectedIndex: 0,
          child: Center(child: Text('Content')),
        ),
      ),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Content'), findsOneWidget);
  });

  testWidgets('incoming shared source opens the sketch editor', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(
      tester,
      initialSharedMedia: [
        SharedMediaFile(
          path: 'void setup() { Serial.begin(115200); }',
          type: SharedMediaType.text,
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Code Library'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('sketch-source-editor')),
      240,
      scrollable: find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final sourceEditor = tester.widget<TextField>(
      find.byKey(const Key('sketch-source-editor')),
    );
    expect(sourceEditor.controller!.text, contains('Serial.begin'));
  });

  testWidgets('a new share opens the editor while ZeroOne is running', (
    tester,
  ) async {
    final sharedMedia = StreamController<List<SharedMediaFile>>.broadcast();
    addTearDown(sharedMedia.close);
    await pumpMakerHub(tester, sharedMediaStream: sharedMedia.stream);
    sharedMedia.add([
      SharedMediaFile(path: 'first-shared-sketch', type: SharedMediaType.text),
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    sharedMedia.add([
      SharedMediaFile(path: 'second-shared-sketch', type: SharedMediaType.text),
    ]);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('sketch-source-editor')),
      240,
      scrollable: find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final sourceEditor = tester.widget<TextField>(
      find.byKey(const Key('sketch-source-editor')),
    );
    expect(sourceEditor.controller!.text, 'second-shared-sketch');
  });

  testWidgets('Connections saves a mock profile and shows live mock data', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(tester);

    await _createProject(tester, 'Mock board');
    await tester.tap(find.text('Connect').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add connection profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Mock (development)'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Connect'));
    await tester.pump();
    expect(find.text('Connecting'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Connected'), findsOneWidget);

    await tester.tap(find.text('Send test message'));
    await tester.pump();
    expect(find.textContaining('{"echo":"ping"}'), findsOneWidget);

    await tester.tap(find.text('Simulate drop'));
    await tester.pump();
    expect(find.text('Reconnecting'), findsOneWidget);
  });

  testWidgets('projects can be edited, duplicated, deleted, and restored', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(tester);

    await _createProject(tester, 'Workshop sensor');
    await tester.tap(find.text('Projects').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Project actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit project'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Workshop hub');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Workshop hub'), findsWidgets);

    await tester.tap(find.text('Projects').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Project actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicate project'));
    await tester.pumpAndSettle();
    expect(find.text('Workshop hub (copy)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final projectCard = find
        .ancestor(
          of: find.text('Workshop hub'),
          matching: find.byType(Dismissible),
        )
        .first;
    await tester.drag(projectCard, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Deleted "Workshop hub".'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Workshop hub'), findsOneWidget);
  });

  testWidgets('theme choice is applied and persisted', (tester) async {
    await pumpMakerHub(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('theme-mode-light')));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('theme_mode'), 'light');
  });
}

Future<void> _createProject(WidgetTester tester, String name) async {
  await tester.tap(find.text('New'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).first, name);
  await tester.tap(find.text('Create project'));
  await tester.pumpAndSettle();
}
