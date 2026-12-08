import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/features/connections/data/connection_permission_service.dart';
import 'package:maker_hub/features/connections/domain/permission_purpose.dart';
import 'package:maker_hub/features/connections/presentation/permission_guide_screen.dart';
import 'package:maker_hub/features/connections/providers/connection_providers.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows permission status and requests missing access', (
    tester,
  ) async {
    final service = _FakeConnectionPermissionService();
    final gateway = _FakeRuntimePermissionGateway({
      RuntimePermission.bluetoothScan: RuntimePermissionStatus.granted,
      RuntimePermission.bluetoothConnect: RuntimePermissionStatus.denied,
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectionPermissionServiceProvider.overrideWithValue(service),
          runtimePermissionGatewayProvider.overrideWithValue(gateway),
          androidApiLevelProvider.overrideWithValue(
            const _FakeAndroidApiLevelProvider(36),
          ),
        ],
        child: const MaterialApp(home: PermissionGuideScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enabled'), findsWidgets);
    expect(find.text('Off'), findsWidgets);
    expect(find.text('Not required'), findsWidgets);

    await tester.tap(
      find.byKey(const Key('enable-permission-bluetoothConnection')),
    );
    await tester.pumpAndSettle();

    expect(service.requested, [PermissionPurpose.bluetoothConnection]);
  });
}

class _FakeConnectionPermissionService implements ConnectionPermissionService {
  final List<PermissionPurpose> requested = [];

  @override
  List<PermissionRequirement> requirementsFor(PermissionPurpose purpose) =>
      purpose.requirements;

  @override
  Future<PermissionRequestOutcome> request(PermissionPurpose purpose) async {
    requested.add(purpose);
    return const PermissionRequestOutcome(granted: true);
  }
}

class _FakeRuntimePermissionGateway implements RuntimePermissionGateway {
  _FakeRuntimePermissionGateway(this.statuses);

  final Map<RuntimePermission, RuntimePermissionStatus> statuses;

  @override
  Future<RuntimePermissionStatus> status(RuntimePermission permission) async =>
      statuses[permission] ?? RuntimePermissionStatus.denied;

  @override
  Future<RuntimePermissionStatus> request(RuntimePermission permission) async =>
      RuntimePermissionStatus.granted;
}

class _FakeAndroidApiLevelProvider implements AndroidApiLevelProvider {
  const _FakeAndroidApiLevelProvider(this.apiLevel);

  final int apiLevel;

  @override
  Future<int?> getApiLevel() async => apiLevel;
}
