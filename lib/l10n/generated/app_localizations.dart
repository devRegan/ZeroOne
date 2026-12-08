// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ZeroOne'**
  String get onboardingTitle;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Build and organize projects for your Arduino, ESP32, and other devices.'**
  String get onboardingWelcome;

  /// No description provided for @onboardingConnectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect and explore'**
  String get onboardingConnectionsTitle;

  /// No description provided for @onboardingConnectionsBody.
  ///
  /// In en, this message translates to:
  /// **'Create a project, choose a connection, then use its dashboard, sensor monitor, and terminal.'**
  String get onboardingConnectionsBody;

  /// No description provided for @onboardingSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay in control'**
  String get onboardingSafetyTitle;

  /// No description provided for @onboardingSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Check your wiring and device failsafes before sending commands. The STOP button and app cannot replace firmware safety logic.'**
  String get onboardingSafetyBody;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingDone.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingDone;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help and getting started'**
  String get helpTitle;

  /// No description provided for @helpIntro.
  ///
  /// In en, this message translates to:
  /// **'Quick guidance for setting up projects and connecting hardware.'**
  String get helpIntro;

  /// No description provided for @helpProjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get helpProjectsTitle;

  /// No description provided for @helpProjectsBody.
  ///
  /// In en, this message translates to:
  /// **'Create a project for each device. Add a dashboard and configure a connection profile before connecting.'**
  String get helpProjectsBody;

  /// No description provided for @helpConnectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get helpConnectionsTitle;

  /// No description provided for @helpConnectionsBody.
  ///
  /// In en, this message translates to:
  /// **'Use Mock to explore without hardware. For real devices, check transport settings, permissions, wiring, and matching baud rates.'**
  String get helpConnectionsBody;

  /// No description provided for @helpSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get helpSafetyTitle;

  /// No description provided for @helpSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Test with actuators disconnected or safely restrained. Configure firmware watchdogs and safe outputs; app STOP commands are best-effort only.'**
  String get helpSafetyBody;

  /// No description provided for @helpDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Backups and privacy'**
  String get helpDataTitle;

  /// No description provided for @helpDataBody.
  ///
  /// In en, this message translates to:
  /// **'Backups exclude secure connection credentials. Diagnostic uploads are not implemented; anonymous diagnostics are off by default.'**
  String get helpDataBody;

  /// No description provided for @helpTroubleshootingTitle.
  ///
  /// In en, this message translates to:
  /// **'Troubleshooting'**
  String get helpTroubleshootingTitle;

  /// No description provided for @helpTroubleshootingBody.
  ///
  /// In en, this message translates to:
  /// **'Check permissions, power, transport settings, and device logs. Disconnect and reconnect if a transport stops responding.'**
  String get helpTroubleshootingBody;

  /// No description provided for @helpReplayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Show the welcome guide again'**
  String get helpReplayOnboarding;

  /// No description provided for @helpPermissionGuide.
  ///
  /// In en, this message translates to:
  /// **'Open permission guide'**
  String get helpPermissionGuide;

  /// No description provided for @errorFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorFallbackTitle;

  /// No description provided for @errorFallbackBody.
  ///
  /// In en, this message translates to:
  /// **'The error was reported to device logs only. Restart the app or open Help in Settings.'**
  String get errorFallbackBody;

  /// No description provided for @errorFallbackRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart the app'**
  String get errorFallbackRestart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
