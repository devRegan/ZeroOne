import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/projects/domain/models/board_type.dart';
import 'package:maker_hub/features/projects/domain/models/code_snippet.dart';
import 'package:maker_hub/features/projects/domain/models/dashboard_layout.dart';
import 'package:maker_hub/features/projects/domain/models/project.dart';
import 'package:maker_hub/features/projects/domain/services/dashboard_sketch_generator.dart';

void main() {
  final project = Project(
    id: 'rc-project',
    name: 'RC Car',
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
    boardType: BoardType.esp32,
    notes: 'Motor driver wiring notes.',
    sensorBindings: const ['battery_v'],
    dashboardLayout: const DashboardLayout(
      widgets: [
        DashboardWidgetConfig(
          id: 'drive',
          type: 'joystick',
          label: 'Drive',
          commandTemplate: 'DRIVE {x},{y}\n',
          stopCommandTemplate: 'DRIVE 0,0\n',
        ),
        DashboardWidgetConfig(
          id: 'temperature',
          type: 'chart',
          label: 'Temperature',
          dataBinding: 'temperature_c',
        ),
      ],
    ),
  );

  test('generates serial command handlers and dashboard sensor output', () {
    final snippet = const DashboardSketchGenerator().generate(
      project: project,
      transport: SketchTransport.usbSerial,
    );

    expect(snippet.content, contains('readCommands(Serial)'));
    expect(snippet.content, contains('command.startsWith("DRIVE ")'));
    expect(snippet.content, contains('const float x'));
    expect(snippet.content, contains('const float y'));
    expect(snippet.content, contains('temperature_c:'));
    expect(snippet.content, contains('battery_v:'));
    expect(snippet.board, BoardType.esp32);
    expect(snippet.projectId, project.id);
    expect(snippet.wiringNotes, project.notes);
    expect(snippet.fileName, 'rc_car_dashboard.ino');

    final restored = CodeSnippet.fromJson(snippet.toJson());
    expect(restored, snippet);
  });

  test('generates a WebSocket server sketch with its required library', () {
    final snippet = const DashboardSketchGenerator().generate(
      project: project,
      transport: SketchTransport.wifiWebSocket,
    );

    expect(snippet.content, contains('#include <WebSocketsServer.h>'));
    expect(snippet.content, contains('webSocket.onEvent(handleWebSocket)'));
    expect(snippet.content, contains('webSocket.broadcastTXT(line)'));
    expect(
      snippet.libraries,
      contains('WebSocketsServer (WebSockets by Markus Sattler)'),
    );
  });
}
