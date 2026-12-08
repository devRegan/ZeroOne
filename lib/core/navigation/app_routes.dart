abstract final class AppRoutes {
  static const home = '/';
  static const projectCreate = '/projects/new';
  static const projectEditPattern = '/projects/:projectId/edit';
  static const projectDashboardPattern = '/projects/:projectId';
  static const sensorMonitorPattern = '/projects/:projectId/sensors';
  static const terminalPattern = '/projects/:projectId/terminal';
  static const dashboardPreview = '/projects/preview';
  static const connections = '/connections';
  static const camera = '/camera';
  static const codeLibrary = '/code-library';
  static const settings = '/settings';
  static const help = '/help';

  static String projectDashboard(String projectId) {
    return '/projects/${Uri.encodeComponent(projectId)}';
  }

  static String sensorMonitor(String projectId) {
    return '/projects/${Uri.encodeComponent(projectId)}/sensors';
  }

  static String terminal(String projectId) {
    return '/projects/${Uri.encodeComponent(projectId)}/terminal';
  }

  static String projectEdit(String projectId) {
    return '/projects/${Uri.encodeComponent(projectId)}/edit';
  }

  static String codeLibraryLocation({
    String? projectId,
    bool generate = false,
    String? shareToken,
  }) {
    final parameters = <String, String>{};
    if (projectId != null) parameters['projectId'] = projectId;
    if (generate) parameters['generate'] = 'true';
    if (shareToken != null) parameters['share'] = shareToken;
    final query = Uri(queryParameters: parameters).query;
    return query.isEmpty ? codeLibrary : '$codeLibrary?$query';
  }
}
