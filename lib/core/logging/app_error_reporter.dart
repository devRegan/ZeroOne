import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app_logger.dart';

abstract final class AppErrorReporter {
  static void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      appLogger.e(
        'Unhandled Flutter error.',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    PlatformDispatcher.instance.onError = (error, stackTrace) {
      appLogger.e(
        'Unhandled asynchronous error.',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    };

    ErrorWidget.builder = (_) => Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFF101416),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Semantics(
              liveRegion: true,
              child: Text(
                'Something went wrong. The error was reported to device logs only. '
                'Restart the app or open Help in Settings.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
