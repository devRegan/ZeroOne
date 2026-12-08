import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/onboarding/presentation/onboarding_dialog.dart';
import 'package:maker_hub/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('welcome guide advances through safety information', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OnboardingDialog(onComplete: () => completed = true),
        ),
      ),
    );

    expect(find.text('Welcome to ZeroOne'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Connect and explore'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Stay in control'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    expect(completed, isTrue);
  });

  testWidgets('settings help route presents safety and privacy guidance', (
    tester,
  ) async {
    await pumpMakerHub(tester);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help and getting started'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Safety'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Safety'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Backups and privacy'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Backups and privacy'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Troubleshooting'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Troubleshooting'), findsOneWidget);
  });
}
