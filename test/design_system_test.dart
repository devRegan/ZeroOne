import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/core/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('status chips label all connection states', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              StatusChip(state: StatusChipState.connected),
              StatusChip(state: StatusChipState.connecting),
              StatusChip(state: StatusChipState.error),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Connecting'), findsOneWidget);
    expect(find.text('Error'), findsOneWidget);
  });

  testWidgets('home layout fits landscape phones and tablet widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    tester.view.physicalSize = const Size(900, 420);
    await pumpMakerHub(tester);
    expect(tester.takeException(), isNull);
    for (final size in [const Size(1024, 768)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
