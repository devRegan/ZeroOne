import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../../features/camera/presentation/camera_screen.dart';
import '../../features/code_library/presentation/code_library_screen.dart';
import '../../features/connections/presentation/connections_screen.dart';
import '../../features/project_dashboard/presentation/project_dashboard_screen.dart';
import '../../features/projects/presentation/project_form_screen.dart';
import '../../features/projects/presentation/projects_screen.dart';
import '../../features/sensor_monitor/presentation/sensor_monitor_screen.dart';
import '../../features/terminal/presentation/terminal_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/onboarding/presentation/help_screen.dart';
import 'app_route_observer.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    observers: [appRouteObserver],
    routes: [
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const ProjectsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.projectCreate,
        builder: (context, state) => const ProjectFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.projectEditPattern,
        builder: (context, state) {
          final projectId = state.pathParameters['projectId'];
          if (projectId == null) {
            throw StateError('The project edit route requires a project ID.');
          }
          return ProjectFormScreen(projectId: projectId);
        },
      ),
      GoRoute(
        path: AppRoutes.terminalPattern,
        builder: (context, state) {
          final projectId = state.pathParameters['projectId'];
          if (projectId == null) {
            throw StateError('The terminal route requires a project ID.');
          }
          return TerminalScreen(projectId: projectId);
        },
      ),
      GoRoute(
        path: AppRoutes.sensorMonitorPattern,
        builder: (context, state) {
          final projectId = state.pathParameters['projectId'];
          if (projectId == null) {
            throw StateError('The sensor monitor route requires a project ID.');
          }
          return SensorMonitorScreen(projectId: projectId);
        },
      ),
      GoRoute(
        path: AppRoutes.projectDashboardPattern,
        builder: (context, state) {
          final projectId = state.pathParameters['projectId'];
          if (projectId == null) {
            throw StateError(
              'The project dashboard route requires a project ID.',
            );
          }
          return ProjectDashboardScreen(projectId: projectId);
        },
      ),
      GoRoute(
        path: AppRoutes.connections,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const ConnectionsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.camera,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const CameraScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.codeLibrary,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: CodeLibraryScreen(
            projectId: state.uri.queryParameters['projectId'],
            generateOnOpen: state.uri.queryParameters['generate'] == 'true',
            incomingShare: switch (state.extra) {
              final List<SharedMediaFile> media => media,
              _ => null,
            },
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.help,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const HelpScreen(),
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
