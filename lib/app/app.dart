import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../core/constants/app_constants.dart';
import '../core/navigation/app_router_provider.dart';
import '../core/navigation/app_routes.dart';
import '../core/logging/app_logger.dart';
import '../core/theme/app_theme.dart';
import '../features/onboarding/presentation/onboarding_dialog.dart';
import '../features/connections/data/connection_foreground_service.dart';
import '../features/connections/providers/connection_providers.dart';
import '../features/connections/presentation/usb_serial_auto_connect_observer.dart';
import '../features/sensor_monitor/providers/sensor_monitor_providers.dart';
import 'providers/app_settings_provider.dart';
import 'providers/onboarding_provider.dart';
import 'providers/theme_mode_provider.dart';
import '../l10n/generated/app_localizations.dart';

class MakerHubApp extends ConsumerStatefulWidget {
  const MakerHubApp({super.key});

  @override
  ConsumerState<MakerHubApp> createState() => _MakerHubAppState();
}

class _MakerHubAppState extends ConsumerState<MakerHubApp>
    with WidgetsBindingObserver {
  StreamSubscription<List<SharedMediaFile>>? _shareSubscription;
  bool? _appliedKeepScreenOn;
  int? _appliedRetentionDays;
  bool _onboardingDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    _shareSubscription = ReceiveSharingIntent.instance.getMediaStream().listen(
      _openSharedContent,
      onError: (Object error, StackTrace stackTrace) {
        appLogger.e(
          'Could not receive shared content.',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_readInitialShare());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_shareSubscription?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused) return;
    final settings = switch (ref.read(appSettingsProvider)) {
      AsyncData<AppSettings>(:final value) => value,
      _ => null,
    };
    if (settings?.stopOnPause != true) return;
    unawaited(_sendFailsafeOnPause());
  }

  Future<void> _sendFailsafeOnPause() async {
    try {
      await ref.read(connectionManagerProvider.notifier).sendFailsafeStopAll();
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not send configured stop commands while the app paused.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _readInitialShare() async {
    try {
      _openSharedContent(await ReceiveSharingIntent.instance.getInitialMedia());
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not read the initial share intent.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _openSharedContent(List<SharedMediaFile> media) {
    if (media.isEmpty || !mounted) return;
    final incomingMedia = List<SharedMediaFile>.unmodifiable(media);
    ref
        .read(appRouterProvider)
        .go(
          AppRoutes.codeLibraryLocation(
            shareToken: DateTime.now().microsecondsSinceEpoch.toString(),
          ),
          extra: incomingMedia,
        );
    unawaited(_resetShareIntent());
  }

  Future<void> _resetShareIntent() async {
    try {
      await ReceiveSharingIntent.instance.reset();
    } on PlatformException catch (error, stackTrace) {
      appLogger.e(
        'Could not reset the consumed share intent.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    ref.listen(onboardingProvider, (previous, next) {
      next.whenData((completed) {
        if (!completed) _scheduleOnboarding();
      });
    });
    final settings = switch (ref.watch(appSettingsProvider)) {
      AsyncData<AppSettings>(:final value) => value,
      _ => null,
    };
    ref.listen(appSettingsProvider, (previous, next) {
      final settings = switch (next) {
        AsyncData<AppSettings>(:final value) => value,
        _ => null,
      };
      if (settings != null && settings.keepScreenOn != _appliedKeepScreenOn) {
        _appliedKeepScreenOn = settings.keepScreenOn;
        unawaited(_setKeepScreenOn(settings.keepScreenOn));
      }
      if (settings != null && settings.retentionDays != _appliedRetentionDays) {
        _appliedRetentionDays = settings.retentionDays;
        unawaited(_applyLogRetention(settings.retentionDays));
      }
    });
    if (settings != null && settings.keepScreenOn != _appliedKeepScreenOn) {
      _appliedKeepScreenOn = settings.keepScreenOn;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_setKeepScreenOn(settings.keepScreenOn));
      });
    }
    if (settings != null && settings.retentionDays != _appliedRetentionDays) {
      _appliedRetentionDays = settings.retentionDays;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_applyLogRetention(settings.retentionDays));
      });
    }
    final themeMode = switch (ref.watch(themeModeProvider)) {
      AsyncData<ThemeMode>(:final value) => value,
      _ => ThemeMode.dark,
    };

    return UsbSerialAutoConnectObserver(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        locale: settings?.languageCode == 'system'
            ? null
            : Locale(settings?.languageCode ?? 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        routerConfig: router,
      ),
    );
  }

  void _scheduleOnboarding() {
    if (_onboardingDialogShown) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _onboardingDialogShown) return;
      final navigatorContext = ref
          .read(appRouterProvider)
          .routerDelegate
          .navigatorKey
          .currentContext;
      if (navigatorContext == null) return;
      _onboardingDialogShown = true;
      showDialog<void>(
        context: navigatorContext,
        barrierDismissible: false,
        builder: (dialogContext) => OnboardingDialog(
          onComplete: () {
            unawaited(_completeOnboarding(dialogContext));
          },
        ),
      );
    });
  }

  Future<void> _completeOnboarding(BuildContext dialogContext) async {
    try {
      await ref.read(onboardingProvider.notifier).complete();
      if (dialogContext.mounted) {
        Navigator.of(dialogContext).pop();
      }
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save onboarding completion.',
        error: error,
        stackTrace: stackTrace,
      );
      if (dialogContext.mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text('Could not save the welcome guide.')),
        );
      }
    }
  }

  Future<void> _setKeepScreenOn(bool enabled) async {
    try {
      await ConnectionForegroundService.setKeepScreenOn(enabled);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not update the keep-screen-on preference.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _applyLogRetention(int days) async {
    if (days <= 0) return;
    try {
      await ref
          .read(sensorSessionRepositoryProvider)
          .purgeBefore(DateTime.now().subtract(Duration(days: days)));
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not apply the sensor log retention setting.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
