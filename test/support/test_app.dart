import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maker_hub/app/app.dart';
import 'package:maker_hub/features/projects/data/database/app_database.dart';
import 'package:maker_hub/features/projects/domain/repositories/credential_store.dart';
import 'package:maker_hub/features/projects/providers/project_providers.dart';
import 'package:maker_hub/app/providers/onboarding_provider.dart';
import 'package:maker_hub/features/connections/domain/device_connection_factory.dart';
import 'package:maker_hub/features/connections/providers/connection_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'unsupported_usb_serial_gateway.dart';

Future<ProviderContainer> pumpMakerHub(
  WidgetTester tester, {
  List<SharedMediaFile> initialSharedMedia = const [],
  Stream<List<SharedMediaFile>> sharedMediaStream = const Stream.empty(),
  DeviceConnectionFactory? connectionFactory,
  bool onboardingCompleted = true,
}) async {
  ReceiveSharingIntent.setMockValues(
    initialMedia: initialSharedMedia,
    mediaStream: sharedMediaStream,
  );
  final database = AppDatabase.forTesting(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      credentialStoreProvider.overrideWithValue(TestCredentialStore()),
      usbSerialGatewayProvider.overrideWithValue(
        const UnsupportedUsbSerialGateway(),
      ),
      onboardingProvider.overrideWith(
        () => _TestOnboardingController(onboardingCompleted),
      ),
      if (connectionFactory != null)
        deviceConnectionFactoryProvider.overrideWithValue(connectionFactory),
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    container.dispose();
    await database.close();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const MakerHubApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

class _TestOnboardingController extends OnboardingController {
  _TestOnboardingController(this.completed);

  final bool completed;

  @override
  Future<bool> build() async => completed;
}

class TestCredentialStore implements CredentialStore {
  final _credentials = <String, Map<String, String>>{};

  @override
  Future<Map<String, String>> read(String projectId) async {
    return Map.unmodifiable(_credentials[projectId] ?? const {});
  }

  @override
  Future<void> write(String projectId, Map<String, String> credentials) async {
    if (credentials.isEmpty) {
      _credentials.remove(projectId);
    } else {
      _credentials[projectId] = Map.of(credentials);
    }
  }

  @override
  Future<void> delete(String projectId) async {
    _credentials.remove(projectId);
  }
}
