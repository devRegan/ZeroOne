import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('project template picker fills project setup and wiring notes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpMakerHub(tester);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('project-template-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ultrasonic / Environmental Monitor').last);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Temperature, humidity, and distance charts, gauges, and logging.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('DHT22 DATA=4'), findsNWidgets(2));
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller
          ?.text,
      'Ultrasonic / Environmental Monitor',
    );

    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('No projects yet'), findsOneWidget);
  });
}
