// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get onboardingTitle => 'Welcome to ZeroOne';

  @override
  String get onboardingWelcome =>
      'Build and organize projects for your Arduino, ESP32, and other devices.';

  @override
  String get onboardingConnectionsTitle => 'Connect and explore';

  @override
  String get onboardingConnectionsBody =>
      'Create a project, choose a connection, then use its dashboard, sensor monitor, and terminal.';

  @override
  String get onboardingSafetyTitle => 'Stay in control';

  @override
  String get onboardingSafetyBody =>
      'Check your wiring and device failsafes before sending commands. The STOP button and app cannot replace firmware safety logic.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingDone => 'Get started';

  @override
  String get helpTitle => 'Help and getting started';

  @override
  String get helpIntro =>
      'Quick guidance for setting up projects and connecting hardware.';

  @override
  String get helpProjectsTitle => 'Projects';

  @override
  String get helpProjectsBody =>
      'Create a project for each device. Add a dashboard and configure a connection profile before connecting.';

  @override
  String get helpConnectionsTitle => 'Connections';

  @override
  String get helpConnectionsBody =>
      'Use Mock to explore without hardware. For real devices, check transport settings, permissions, wiring, and matching baud rates.';

  @override
  String get helpSafetyTitle => 'Safety';

  @override
  String get helpSafetyBody =>
      'Test with actuators disconnected or safely restrained. Configure firmware watchdogs and safe outputs; app STOP commands are best-effort only.';

  @override
  String get helpDataTitle => 'Backups and privacy';

  @override
  String get helpDataBody =>
      'Backups exclude secure connection credentials. Diagnostic uploads are not implemented; anonymous diagnostics are off by default.';

  @override
  String get helpTroubleshootingTitle => 'Troubleshooting';

  @override
  String get helpTroubleshootingBody =>
      'Check permissions, power, transport settings, and device logs. Disconnect and reconnect if a transport stops responding.';

  @override
  String get helpReplayOnboarding => 'Show the welcome guide again';

  @override
  String get helpPermissionGuide => 'Open permission guide';

  @override
  String get errorFallbackTitle => 'Something went wrong';

  @override
  String get errorFallbackBody =>
      'The error was reported to device logs only. Restart the app or open Help in Settings.';

  @override
  String get errorFallbackRestart => 'Restart the app';
}
