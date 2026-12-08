import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maker_hub/features/camera/domain/camera_stream_settings.dart';
import 'package:maker_hub/features/camera/providers/camera_stream_provider.dart'
    show cameraStreamSessionProvider;

import 'support/test_app.dart';

void main() {
  testWidgets('camera tab exposes stream modes and live output settings', (
    tester,
  ) async {
    final container = await pumpMakerHub(tester);

    await tester.tap(find.text('Camera').last);
    await tester.pumpAndSettle();

    expect(find.text('Camera sharing'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Share mode'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('camera-share-mode')), findsOneWidget);
    await tester.tap(find.byKey(const Key('camera-share-mode')));
    await tester.pumpAndSettle();
    expect(find.text('Phone hosts MJPEG'), findsNWidgets(2));
    expect(find.text('Snapshot only'), findsOneWidget);
    await tester.tap(find.text('Phone hosts MJPEG').last);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, 700));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('camera-resolution')));
    await tester.tap(find.byKey(const Key('camera-resolution')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('720p (1280×720)'));
    await tester.pumpAndSettle();

    expect(
      container.read(cameraStreamSessionProvider).settings.resolution,
      CameraResolutionPreset.hd720,
    );
    expect(tester.takeException(), isNull);
  });
}
