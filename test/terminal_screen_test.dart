import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:maker_hub/features/connections/providers/connection_providers.dart'
    show connectionManagerProvider;
import 'package:maker_hub/features/projects/providers/project_providers.dart'
    show appDatabaseProvider;

import 'support/test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('terminal sends, receives, filters, and saves quick commands', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final container = await pumpMakerHub(tester);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Terminal test project',
    );
    await tester.tap(find.text('Create project'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Terminal'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Connect Mock'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Connected'), findsOneWidget);

    await tester.tap(find.byKey(const Key('terminal-add-quick-command')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'LED ON');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final quickCommand = find.byKey(const Key('terminal-quick-LED ON'));
    expect(quickCommand, findsOneWidget);

    await tester.tap(quickCommand);
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('terminal-send')));
    await tester.tap(find.byKey(const Key('terminal-send')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(find.text('TX'), findsOneWidget);
    expect(find.textContaining('"echo"'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('terminal-search')));
    await tester.enterText(find.byKey(const Key('terminal-search')), 'LED ON');
    await tester.pump();
    expect(find.text('TX'), findsOneWidget);
    expect(find.textContaining('"echo"'), findsWidgets);
    await tester.enterText(
      find.byKey(const Key('terminal-search')),
      'not present',
    );
    await tester.pump();
    expect(find.text('No entries match this filter.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('terminal-search')), '');
    await tester.pump();
    final database = container.read(appDatabaseProvider);
    final projectRow = await database
        .select(database.projectEntries)
        .getSingle();
    final connectionManager = container.read(
      connectionManagerProvider.notifier,
    );
    await Future.wait([
      for (var index = 0; index < 600; index++)
        connectionManager.send(
          projectRow.id,
          Uint8List.fromList(utf8.encode('burst_$index')),
        ),
    ]);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('incoming chunks dropped'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('terminal-search')),
      'burst_599',
    );
    await tester.pump();
    expect(find.textContaining('burst_599'), findsWidgets);

    final projectPayload =
        jsonDecode(projectRow.payload) as Map<String, dynamic>;
    expect(projectPayload['terminalQuickCommands'], ['LED ON']);
    expect(tester.takeException(), isNull);
  });
}
