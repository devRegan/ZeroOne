import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/logging/app_error_reporter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppErrorReporter.install();
  runApp(const ProviderScope(child: MakerHubApp()));
}
