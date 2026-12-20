import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../app/providers/theme_mode_provider.dart';
import '../../connections/presentation/permission_guide_screen.dart';
import '../../../app/providers/app_settings_provider.dart';
import '../../connections/data/connection_foreground_service.dart';
import '../../projects/data/services/app_data_backup_service.dart';
import '../../projects/providers/project_providers.dart';
import '../../sensor_monitor/providers/sensor_monitor_providers.dart';
import '../../../core/navigation/app_routes.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _themeOptions = <_ThemeOption>[
    _ThemeOption(ThemeMode.system, 'System', Icons.settings_brightness),
    _ThemeOption(ThemeMode.light, 'Light', Icons.light_mode_outlined),
    _ThemeOption(ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeModeState = ref.watch(themeModeProvider);
    final settingsState = ref.watch(appSettingsProvider);

    return MakerHubScaffold(
      title: 'Settings',
      selectedIndex: 4,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SectionHeader(
            title: 'Your preferences',
            subtitle: 'Personalize your ZeroOne experience',
          ),
          const SizedBox(height: 24),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Appearance',
                  subtitle: 'Choose a theme for the app',
                ),
                const SizedBox(height: 16),
                themeModeState.when(
                  data: (mode) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in _themeOptions)
                        ChoiceChip(
                          key: Key('theme-mode-${option.mode.name}'),
                          avatar: Icon(option.icon, size: 18),
                          label: Text(option.label),
                          selected: mode == option.mode,
                          onSelected: (selected) {
                            if (selected) {
                              unawaited(
                                ref
                                    .read(themeModeProvider.notifier)
                                    .setThemeMode(option.mode),
                              );
                            }
                          },
                        ),
                    ],
                  ),
                  loading: () => const LoadingState(
                    message: 'Loading saved theme preference',
                  ),
                  error: (error, stackTrace) => ErrorState(
                    title: 'Theme preference unavailable',
                    message: error.toString(),
                    action: PrimaryButton(
                      label: 'Retry',
                      icon: Icons.refresh,
                      onPressed: () => ref.invalidate(themeModeProvider),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help and getting started'),
              subtitle: const Text(
                'Tutorial, troubleshooting, safety, and privacy guidance',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.help),
            ),
          ),
          const SizedBox(height: 16),
          settingsState.when(
            data: (settings) =>
                _buildReliabilitySettings(context, ref, settings),
            loading: () => const AppCard(
              child: LoadingState(message: 'Loading app preferences'),
            ),
            error: (error, stackTrace) => AppCard(
              child: ErrorState(
                title: 'App preferences unavailable',
                message: error.toString(),
                action: PrimaryButton(
                  label: 'Retry',
                  icon: Icons.refresh,
                  onPressed: () => ref.invalidate(appSettingsProvider),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Permissions',
                  subtitle: 'Review and manage Android app access',
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Permission guide'),
                  subtitle: const Text(
                    'See what is enabled and change access in Android settings',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const PermissionGuideScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReliabilitySettings(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) => Column(
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Preferences',
              subtitle: 'Connection defaults and device behavior',
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: settings.languageCode,
              decoration: const InputDecoration(labelText: 'Language'),
              items: const [
                DropdownMenuItem(value: 'system', child: Text('System')),
                DropdownMenuItem(value: 'en', child: Text('English')),
              ],
              onChanged: (value) {
                if (value != null) {
                  _saveSettings(
                    context,
                    ref,
                    settings.copyWith(languageCode: value),
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: settings.defaultBaudRate,
              decoration: const InputDecoration(
                labelText: 'Default serial baud rate',
              ),
              items:
                  const [
                        9600,
                        19200,
                        38400,
                        57600,
                        115200,
                        230400,
                        460800,
                        921600,
                      ]
                      .map(
                        (rate) => DropdownMenuItem(
                          value: rate,
                          child: Text('$rate baud'),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) {
                  _saveSettings(
                    context,
                    ref,
                    settings.copyWith(defaultBaudRate: value),
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: settings.unitSystem,
              decoration: const InputDecoration(labelText: 'Units'),
              items: const [
                DropdownMenuItem(value: 'metric', child: Text('Metric')),
                DropdownMenuItem(value: 'imperial', child: Text('Imperial')),
              ],
              onChanged: (value) {
                if (value != null) {
                  _saveSettings(
                    context,
                    ref,
                    settings.copyWith(unitSystem: value),
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable auto-reconnect'),
              subtitle: const Text(
                'Allow reconnect for profiles that have it enabled',
              ),
              value: settings.autoReconnect,
              onChanged: (value) => _saveSettings(
                context,
                ref,
                settings.copyWith(autoReconnect: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Haptic feedback'),
              value: settings.hapticsEnabled,
              onChanged: (value) => _saveSettings(
                context,
                ref,
                settings.copyWith(hapticsEnabled: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Keep screen on'),
              subtitle: const Text('Prevent display sleep while using ZeroOne'),
              value: settings.keepScreenOn,
              onChanged: (value) async {
                try {
                  await ConnectionForegroundService.setKeepScreenOn(value);
                  await ref
                      .read(appSettingsProvider.notifier)
                      .save(settings.copyWith(keepScreenOn: value));
                } on PlatformException catch (error) {
                  if (context.mounted) {
                    _showError(
                      context,
                      'Could not change screen behavior: $error',
                    );
                  }
                } catch (error) {
                  if (context.mounted) {
                    _showError(context, 'Could not save setting: $error');
                  }
                }
              },
            ),
            DropdownButtonFormField<int>(
              initialValue: settings.retentionDays,
              decoration: const InputDecoration(
                labelText: 'Sensor data retention',
              ),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Keep all')),
                DropdownMenuItem(value: 7, child: Text('7 days')),
                DropdownMenuItem(value: 30, child: Text('30 days')),
                DropdownMenuItem(value: 90, child: Text('90 days')),
              ],
              onChanged: (value) {
                if (value != null) {
                  unawaited(_setRetention(context, ref, settings, value));
                }
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Safety',
              subtitle: 'Configure connection-loss protection',
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Send stop command on disconnect'),
              value: settings.stopOnDisconnect,
              onChanged: (value) => _saveSettings(
                context,
                ref,
                settings.copyWith(stopOnDisconnect: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Send stop command when app pauses'),
              subtitle: const Text(
                'The connection stays active; a STOP is sent before backgrounding.',
              ),
              value: settings.stopOnPause,
              onChanged: (value) => _saveSettings(
                context,
                ref,
                settings.copyWith(stopOnPause: value),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Failsafe stop command'),
              subtitle: Text(
                settings.stopCommand.trim().isEmpty
                    ? 'Not configured'
                    : settings.stopCommand.trim(),
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _editTextSetting(
                context,
                title: 'Failsafe stop command',
                initialValue: settings.stopCommand,
                onSave: (value) => _saveSettings(
                  context,
                  ref,
                  settings.copyWith(stopCommand: value),
                ),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Heartbeat packets'),
              subtitle: const Text(
                'Enable only when the connected firmware recognizes the payload.',
              ),
              value: settings.heartbeatEnabled,
              onChanged: (value) => _saveSettings(
                context,
                ref,
                settings.copyWith(heartbeatEnabled: value),
              ),
            ),
            if (settings.heartbeatEnabled) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Heartbeat payload'),
                subtitle: Text(settings.heartbeatPayload.trim()),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => _editTextSetting(
                  context,
                  title: 'Heartbeat payload',
                  initialValue: settings.heartbeatPayload,
                  onSave: (value) => _saveSettings(
                    context,
                    ref,
                    settings.copyWith(heartbeatPayload: value),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: settings.heartbeatIntervalSeconds
                    .clamp(1, 10)
                    .toInt(),
                decoration: const InputDecoration(
                  labelText: 'Heartbeat interval',
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Every second')),
                  DropdownMenuItem(value: 2, child: Text('Every 2 seconds')),
                  DropdownMenuItem(value: 5, child: Text('Every 5 seconds')),
                  DropdownMenuItem(value: 10, child: Text('Every 10 seconds')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _saveSettings(
                      context,
                      ref,
                      settings.copyWith(heartbeatIntervalSeconds: value),
                    );
                  }
                },
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Data and diagnostics',
              subtitle: 'Back up local data and control diagnostics',
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Anonymous diagnostic logging'),
              subtitle: const Text(
                'Off by default. This version does not upload diagnostic data.',
              ),
              value: settings.anonymousLoggingEnabled,
              onChanged: (value) => _saveSettings(
                context,
                ref,
                settings.copyWith(anonymousLoggingEnabled: value),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.backup_outlined),
              title: const Text('Back up all data'),
              subtitle: const Text(
                'Projects, code, sensor logs, and preferences. Passwords are excluded.',
              ),
              onTap: () => unawaited(_backup(context, ref, settings)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.settings_backup_restore),
              title: const Text('Restore backup'),
              subtitle: const Text('Adds the backup alongside existing data'),
              onTap: () => unawaited(_restore(context, ref)),
            ),
          ],
        ),
      ),
    ],
  );

  Future<void> _saveSettings(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    try {
      await ref.read(appSettingsProvider.notifier).save(settings);
    } catch (error) {
      if (context.mounted) {
        _showError(context, 'Could not save setting: $error');
      }
    }
  }

  Future<void> _setRetention(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
    int days,
  ) async {
    try {
      await ref
          .read(appSettingsProvider.notifier)
          .save(settings.copyWith(retentionDays: days));
      if (days > 0) {
        await ref
            .read(sensorSessionRepositoryProvider)
            .purgeBefore(DateTime.now().subtract(Duration(days: days)));
      }
    } catch (error) {
      if (context.mounted) {
        _showError(context, 'Could not update data retention: $error');
      }
    }
  }

  Future<void> _backup(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    try {
      final service = _backupService(ref);
      final themeMode = switch (ref.read(themeModeProvider)) {
        AsyncData<ThemeMode>(:final value) => value,
        _ => ThemeMode.dark,
      };
      final result = await service.shareBackup(
        settings: settings,
        themeMode: themeMode,
      );
      if (context.mounted && result.status == ShareResultStatus.unavailable) {
        _showError(context, 'No app is available to share the backup.');
      }
    } catch (error) {
      if (context.mounted) _showError(context, 'Backup failed: $error');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore backup?'),
        content: const Text(
          'Imported projects and sensor logs will be added to existing data. '
          'Connection passwords are not part of backups.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Choose backup'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (files.isEmpty) return;
      final file = files.single;
      final length = await file.length();
      if (length == null) {
        throw const FileSystemException('The selected backup size is unknown.');
      }
      if (length > AppDataBackupService.maxBackupBytes) {
        throw const FormatException('Backups must be 50 MB or smaller.');
      }
      final restored = await _backupService(ref)
          .restoreBackup(await file.readAsBytes());
      await ref.read(appSettingsProvider.notifier).save(restored.settings);
      await ref
          .read(themeModeProvider.notifier)
          .setThemeMode(restored.themeMode);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Backup data restored.')));
      }
    } on PlatformException catch (error) {
      if (context.mounted) _showError(context, 'Could not open backup: $error');
    } catch (error) {
      if (context.mounted) _showError(context, 'Restore failed: $error');
    }
  }

  AppDataBackupService _backupService(WidgetRef ref) => AppDataBackupService(
    database: ref.read(appDatabaseProvider),
    projectRepository: ref.read(projectRepositoryProvider),
    codeSnippetRepository: ref.read(codeSnippetRepositoryProvider),
    sensorSessionRepository: ref.read(sensorSessionRepositoryProvider),
  );

  Future<void> _editTextSetting(
    BuildContext context, {
    required String title,
    required String initialValue,
    required ValueChanged<String> onSave,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Include any required line ending',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) onSave(value);
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ThemeOption {
  const _ThemeOption(this.mode, this.label, this.icon);

  final ThemeMode mode;
  final String label;
  final IconData icon;
}
