import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/projects/data/database/app_database.dart';
import 'package:maker_hub/features/projects/data/repositories/drift_code_snippet_repository.dart';
import 'package:maker_hub/features/projects/data/repositories/drift_project_repository.dart';
import 'package:maker_hub/features/projects/domain/models/project.dart';
import 'package:maker_hub/features/projects/domain/templates/project_template.dart';
import 'package:maker_hub/features/projects/domain/models/board_type.dart';
import 'package:maker_hub/features/protocol/domain/protocol_settings.dart';

import 'support/test_app.dart';

void main() {
  test(
    'each project template pairs widgets, parser bindings, notes, and sketch',
    () {
      expect(ProjectTemplate.values, hasLength(6));

      for (final template in ProjectTemplate.values) {
        final layout = template.dashboardLayout;
        final widgets = layout.pages.single.widgets;
        final bindings = template.sensorBindings.toSet();

        expect(template.board, BoardType.esp32);
        expect(template.sketchName, endsWith('.ino'));
        expect(template.sketch, contains('void setup()'));
        expect(template.sketch, contains('void loop()'));
        expect(template.projectNotes, contains(template.wiringNote));
        expect(
          template.protocolSettings.parserType,
          ProtocolParserType.keyValue,
        );
        expect(layout.activePageId, layout.pages.single.id);
        expect(widgets, isNotEmpty);
        expect(
          widgets
              .where((widget) => widget.dataBinding.isNotEmpty)
              .map((widget) => widget.dataBinding)
              .toSet(),
          everyElement(isIn(bindings)),
        );
        for (final binding in bindings) {
          expect(template.sketch, contains(binding));
        }
        for (final widget in widgets.where(
          (widget) => widget.commandTemplate.isNotEmpty,
        )) {
          final command = widget.commandTemplate.trim().split(' ').first;
          expect(template.sketch, contains(command));
        }

        final snippet = template.createCodeSnippet('project-id');
        expect(snippet.projectId, 'project-id');
        expect(snippet.fileName, template.sketchName);
        expect(snippet.wiringNotes, template.wiringNote);
        expect(snippet.notes, contains(template.serialBehavior));
        expect(snippet.libraries, isNotEmpty);
        expect(snippet.content, contains(template.wiringNote));
        expect(snippet.content, contains(template.sketch));
      }
    },
  );

  test('drone arm control requires confirmation and is a safe demo sketch', () {
    final arm = ProjectTemplate.drone.dashboardLayout.pages.single.widgets
        .singleWhere((widget) => widget.id == 'arm');
    expect(arm.confirmBeforeCommand, isTrue);
    expect(ProjectTemplate.drone.sketch, contains('drives no motors'));
    expect(ProjectTemplate.drone.sketch, contains('ARM '));
  });

  test('templates expose each requested control category', () {
    final rcCar = ProjectTemplate.rcCar.dashboardLayout.pages.single.widgets;
    expect(
      rcCar.map((widget) => widget.type),
      containsAll([
        'joystick',
        'dpad',
        'slider',
        'switch',
        'button',
        'value',
        'phoneSensor',
      ]),
    );
    final tilt = rcCar.singleWhere((widget) => widget.id == 'phone-tilt');
    expect(tilt.commandTemplate, 'DRIVE {x},{y}\n');
    expect(tilt.stopCommandTemplate, 'DRIVE 0,0\n');

    final robotArm =
        ProjectTemplate.robotArm.dashboardLayout.pages.single.widgets;
    expect(robotArm.where((widget) => widget.type == 'slider'), hasLength(5));
    expect(
      robotArm.map((widget) => widget.label),
      containsAll(['Home pose', 'Work pose']),
    );

    final home =
        ProjectTemplate.homeController.dashboardLayout.pages.single.widgets;
    expect(
      home.map((widget) => widget.label),
      containsAll([
        'Daily schedule',
        'Schedule start hour',
        'Schedule end hour',
      ]),
    );
    expect(
      home.singleWhere((widget) => widget.id == 'schedule-start').initialValue,
      8,
    );
    expect(
      home.singleWhere((widget) => widget.id == 'schedule-end').initialValue,
      18,
    );
  });

  test(
    'selected template persists its project and sketch as one bundle',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final projects = DriftProjectRepository(
          database: database,
          credentialStore: TestCredentialStore(),
        );
        final snippets = DriftCodeSnippetRepository(database: database);
        final template = ProjectTemplate.robotArm;
        final project = Project(
          id: 'template-project',
          name: template.title,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
          boardType: template.board,
          icon: template.icon,
          dashboardLayout: template.dashboardLayout,
          notes: template.projectNotes,
          protocolSettings: template.protocolSettings,
          sensorBindings: template.sensorBindings,
          sensorBindingsConfigured: true,
        );

        await projects.importBundle(project, [
          template.createCodeSnippet(project.id),
        ]);

        final savedProject = await projects.findById(project.id);
        final savedSketch = await snippets.watchByProject(project.id).first;
        expect(savedProject?.dashboardLayout, template.dashboardLayout);
        expect(savedSketch.single.content, contains('servo signal pins'));
      } finally {
        await database.close();
      }
    },
  );
}
