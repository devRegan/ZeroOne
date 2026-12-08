import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/connections/domain/permission_purpose.dart';
import 'package:maker_hub/features/connections/presentation/permission_rationale_screen.dart';
import 'package:maker_hub/features/connections/providers/connection_providers.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets("permission request waits for the user's continue action", (
    tester,
  ) async {
    final permissions = _FakeConnectionPermissionService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectionPermissionServiceProvider.overrideWithValue(permissions),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => const PermissionRationaleScreen(
                        purpose: PermissionPurpose.bluetoothConnection,
                      ),
                    ),
                  );
                },
                child: const Text('Open rationale'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open rationale'));
    await tester.pumpAndSettle();
    expect(permissions.requestCount, 0);
    expect(find.text('Nearby Bluetooth devices'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(permissions.requestCount, 1);
    expect(find.text('Open rationale'), findsOneWidget);
  });
}

class _FakeConnectionPermissionService implements ConnectionPermissionService {
  int requestCount = 0;

  @override
  List<PermissionRequirement> requirementsFor(PermissionPurpose purpose) =>
      purpose.requirements;

  @override
  Future<PermissionRequestOutcome> request(PermissionPurpose purpose) async {
    requestCount++;
    return const PermissionRequestOutcome(granted: true);
  }
}
