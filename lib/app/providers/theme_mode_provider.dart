import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/logging/app_logger.dart';

final themeModeProvider = AsyncNotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return _parseThemeMode(
        preferences.getString(AppConstants.themeModePreferenceKey),
      );
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not load the saved theme mode.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        AppConstants.themeModePreferenceKey,
        mode.name,
      );
      if (!saved) {
        throw StateError('The selected theme mode could not be saved.');
      }
      state = AsyncData(mode);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save the selected theme mode.',
        error: error,
        stackTrace: stackTrace,
      );
      state = AsyncError(error, stackTrace);
    }
  }

  ThemeMode _parseThemeMode(String? value) {
    return switch (value) {
      'system' => ThemeMode.system,
      'light' => ThemeMode.light,
      'dark' || null => ThemeMode.dark,
      _ => _unknownThemeMode(value),
    };
  }

  ThemeMode _unknownThemeMode(String value) {
    appLogger.w('Ignoring unrecognized saved theme mode "$value".');
    return ThemeMode.dark;
  }
}
