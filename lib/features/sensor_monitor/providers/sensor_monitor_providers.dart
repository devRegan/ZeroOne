import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../projects/providers/project_providers.dart';
import '../data/sensor_session_repository.dart';

final sensorSessionRepositoryProvider = Provider<SensorSessionRepository>(
  (ref) => SensorSessionRepository(database: ref.watch(appDatabaseProvider)),
);
