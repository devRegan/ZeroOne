import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

import 'package:maker_hub/features/projects/domain/models/dashboard_layout.dart';
import 'package:maker_hub/features/project_dashboard/presentation/dashboard_widget_renderer.dart';
import 'package:maker_hub/features/project_dashboard/presentation/dashboard_widget_settings_sheet.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('dashboard widget settings round-trip through JSON', () {
    const config = DashboardWidgetConfig(
      id: 'motor',
      type: 'button',
      order: 2,
      label: 'Motor',
      icon: 'power',
      color: 0xff00ff00,
      x: 1,
      y: 2,
      width: 2,
      height: 1,
      commandTemplate: 'M{speed}\n',
      releaseCommandTemplate: 'M0\n',
      stopCommandTemplate: 'STOP\n',
      dataBinding: 'speed',
      unit: 'rpm',
      minValue: 0,
      maxValue: 255,
      initialValue: 90,
      step: 5,
      deadZone: 0.2,
      rateLimitMs: 80,
      repeatIntervalMs: 250,
      momentary: true,
      confirmBeforeCommand: true,
      hapticsEnabled: false,
      soundEnabled: true,
      options: ['low', 'high'],
    );

    expect(DashboardWidgetConfig.fromJson(config.toJson()), config);
  });

  testWidgets('invalid slider bounds render with a safe fallback range', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 180,
            child: DashboardWidgetRenderer(
              config: const DashboardWidgetConfig(
                id: 'invalid-slider',
                type: 'slider',
                minValue: 10,
                maxValue: 0,
              ),
              value: null,
              log: const [],
              onCommand: (_, _) async {},
            ),
          ),
        ),
      ),
    );

    expect(find.byType(Slider), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('imperial preference converts displayed temperature', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 180,
            child: DashboardWidgetRenderer(
              config: const DashboardWidgetConfig(
                id: 'temperature',
                type: 'value',
                unit: 'C',
              ),
              value: 0,
              log: const [],
              onCommand: (_, _) async {},
              unitSystem: 'imperial',
            ),
          ),
        ),
      ),
    );

    expect(find.text('32 °F'), findsOneWidget);
  });

  testWidgets('safety-critical switches confirm before sending commands', (
    tester,
  ) async {
    var commandCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 180,
            child: DashboardWidgetRenderer(
              config: const DashboardWidgetConfig(
                id: 'arm',
                type: 'switch',
                confirmBeforeCommand: true,
                commandTemplate: 'ARM {value}\n',
              ),
              value: null,
              log: const [],
              onCommand: (_, _) async => commandCount++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Confirm safety action'), findsOneWidget);
    expect(commandCount, 0);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(commandCount, 0);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(commandCount, 1);
  });

  testWidgets('widget settings reject an invalid slider range', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    DashboardWidgetConfig? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                saved = await showModalBottomSheet<DashboardWidgetConfig>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const DashboardWidgetSettingsSheet(
                    config: DashboardWidgetConfig(id: 'slider', type: 'slider'),
                    value: null,
                  ),
                );
              },
              child: const Text('Open settings'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    final minimumField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Minimum',
    );
    await tester.ensureVisible(minimumField);
    await tester.enterText(minimumField, 'not a number');
    await tester.tap(find.text('Save widget'));
    await tester.pumpAndSettle();

    expect(
      find.text('Range and joystick settings must be valid numbers.'),
      findsOneWidget,
    );
    expect(saved, isNull);

    await tester.enterText(minimumField, '200');
    await tester.tap(find.text('Save widget'));
    await tester.pumpAndSettle();

    expect(find.text('Maximum must be greater than minimum.'), findsOneWidget);
    expect(saved, isNull);

    final maximumField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Maximum',
    );
    await tester.ensureVisible(maximumField);
    await tester.enterText(maximumField, '201');
    await tester.tap(find.text('Save widget'));
    await tester.pumpAndSettle();

    expect(saved?.minValue, 200);
    expect(saved?.maxValue, 201);
  });

  testWidgets('sample dashboard connects to Mock and displays parsed values', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(tester);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Dashboard demo');
    await tester.tap(find.text('Create project'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dashboard-widget-grid')), findsOneWidget);
    expect(find.text('Temperature'), findsOneWidget);
    expect(find.text('Connect Mock'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dashboard-connection-action')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('21 C'), findsWidgets);

    await tester.tap(find.text('Press and hold'));
    await tester.pump();
    expect(find.textContaining('"echo"'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('editor saves custom widgets and pages across dashboard reopen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(tester);
    await _createProject(tester, 'Custom controller');

    await tester.tap(find.byKey(const Key('dashboard-edit-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dashboard-add-widget')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Button'));
    await tester.pumpAndSettle();

    expect(find.text('Button'), findsWidgets);
    final initialConfig = tester
        .widget<DashboardWidgetRenderer>(
          find.byType(DashboardWidgetRenderer).first,
        )
        .config;
    final dragHandle = find.byKey(Key('dashboard-drag-${initialConfig.id}'));
    await tester.ensureVisible(dragHandle);
    final dragStart = tester.getCenter(dragHandle);
    final dashboardGrid = tester.getRect(
      find.byKey(const Key('dashboard-widget-grid')),
    );
    final dragTarget = Offset(
      dashboardGrid.left + dashboardGrid.width * 0.35,
      dashboardGrid.top + 240,
    );
    await tester.dragFrom(dragStart, dragTarget - dragStart);
    await tester.pumpAndSettle();
    final movedConfig = tester
        .widget<DashboardWidgetRenderer>(
          find.byType(DashboardWidgetRenderer).first,
        )
        .config;
    expect(movedConfig.x, greaterThan(0));
    expect(movedConfig.y, greaterThan(0));

    await tester.drag(
      find.byKey(const Key('dashboard-resize-handle')),
      const Offset(70, 120),
    );
    await tester.pumpAndSettle();
    final resizedConfig = tester
        .widget<DashboardWidgetRenderer>(
          find.byType(DashboardWidgetRenderer).first,
        )
        .config;
    expect(resizedConfig.width, greaterThan(movedConfig.width));
    expect(resizedConfig.height, greaterThan(movedConfig.height));

    await tester.tap(
      find.byKey(Key('dashboard-widget-actions-${initialConfig.id}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('dashboard-settings-${initialConfig.id}')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Throttle');
    await tester.tap(find.text('Save widget'));
    await tester.pumpAndSettle();
    expect(find.text('Throttle'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dashboard-undo')));
    await tester.pumpAndSettle();
    expect(find.text('Button'), findsWidgets);
    await tester.tap(find.byKey(const Key('dashboard-redo')));
    await tester.pumpAndSettle();
    expect(find.text('Throttle'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dashboard-add-page')));
    await tester.pumpAndSettle();
    expect(find.text('Page 2'), findsWidgets);
    await tester.tap(find.byKey(const Key('dashboard-add-widget')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'LED indicator'));
    await tester.pumpAndSettle();
    expect(find.text('LED indicator'), findsWidgets);

    await tester.tap(find.text('Page 1').last);
    await tester.pumpAndSettle();
    expect(find.text('Throttle'), findsOneWidget);
    await tester.tap(find.text('Page 2').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Projects').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom controller'));
    await tester.pumpAndSettle();

    expect(find.text('LED indicator'), findsOneWidget);
    expect(find.text('Page 2'), findsWidgets);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Page 2'))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Page 1').last);
    await tester.pumpAndSettle();
    expect(find.text('Throttle'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dashboard-edit-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dashboard-layout-lock')));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard layout is locked'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dashboard-unlock-layout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dashboard-edit-mode')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dashboard-add-widget')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _createProject(WidgetTester tester, String name) async {
  await tester.tap(find.text('New'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).first, name);
  await tester.tap(find.text('Create project'));
  await tester.pumpAndSettle();
}
