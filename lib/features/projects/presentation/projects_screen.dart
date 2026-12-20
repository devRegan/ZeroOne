import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/result.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../../core/widgets/maker_hub_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../data/services/project_file_service.dart';
import '../domain/models/board_type.dart';
import '../domain/models/deleted_project_snapshot.dart';
import '../domain/models/project.dart';
import '../domain/models/project_sort_order.dart';
import '../providers/project_providers.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _searchController = TextEditingController();

  String _searchQuery = '';
  ProjectSortOrder _sortOrder = ProjectSortOrder.recentlyUpdated;
  bool _isImporting = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider);
    return MakerHubScaffold(
      title: 'ZeroOne',
      selectedIndex: 0,
      child: projects.when(
        data: _buildProjectList,
        loading: () => const Center(
          child: LoadingState(message: 'Loading your projects...'),
        ),
        error: (error, stackTrace) => Center(
          child: ErrorState(
            title: 'Could not load projects',
            message: error.toString(),
            action: TextButton(
              onPressed: () => ref.invalidate(projectsProvider),
              child: const Text('Try again'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectList(List<Project> projects) {
    final visibleProjects = _filterAndSort(projects);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionHeader(
          title: 'Projects',
          subtitle: '${projects.length} saved projects',
          trailing: Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                tooltip: 'Import project',
                onPressed: _isImporting ? null : _importProject,
                icon: _isImporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.file_upload_outlined),
              ),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.projectCreate),
                icon: const Icon(Icons.add),
                label: const Text('New'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'Search projects',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchQuery.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    icon: const Icon(Icons.clear),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: PopupMenuButton<ProjectSortOrder>(
            tooltip: 'Sort projects',
            initialValue: _sortOrder,
            onSelected: (order) => setState(() => _sortOrder = order),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ProjectSortOrder.recentlyUpdated,
                child: Text('Recently updated'),
              ),
              PopupMenuItem(value: ProjectSortOrder.name, child: Text('Name')),
              PopupMenuItem(
                value: ProjectSortOrder.newest,
                child: Text('Newest'),
              ),
              PopupMenuItem(
                value: ProjectSortOrder.oldest,
                child: Text('Oldest'),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort, size: 20),
                  const SizedBox(width: 8),
                  Text(_sortLabel(_sortOrder)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (visibleProjects.isEmpty)
          AppCard(
            child: EmptyState(
              title: projects.isEmpty ? 'No projects yet' : 'No matches',
              message: projects.isEmpty
                  ? 'Create a project to keep its board details, notes, '
                        'dashboard, and code together.'
                  : 'Try a different search term.',
              icon: Icons.folder_open_outlined,
              action: projects.isEmpty
                  ? PrimaryButton(
                      label: 'Create project',
                      icon: Icons.add,
                      onPressed: () => context.go(AppRoutes.projectCreate),
                    )
                  : null,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 12.0;
              final columns = constraints.maxWidth >= 760 ? 2 : 1;
              final cardWidth = columns == 1
                  ? constraints.maxWidth
                  : (constraints.maxWidth - spacing) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final project in visibleProjects)
                    SizedBox(
                      width: cardWidth,
                      child: _buildProjectTile(project),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildProjectTile(Project project) {
    final colorScheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(project.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _deleteProject(project),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(Icons.delete_outline, color: colorScheme.onError),
      ),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: Icon(_projectIcon(project.icon)),
          ),
          title: Text(
            project.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              project.description.trim().isEmpty
                  ? project.boardType.label
                  : '${project.boardType.label} · ${project.description}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          trailing: IconButton(
            tooltip: 'Project actions',
            onPressed: () => unawaited(_openProjectActions(project)),
            icon: const Icon(Icons.more_vert),
          ),
          onTap: () => context.go(AppRoutes.projectDashboard(project.id)),
          onLongPress: () => unawaited(_openProjectActions(project)),
        ),
      ),
    );
  }

  List<Project> _filterAndSort(List<Project> projects) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = projects.where((project) {
      if (query.isEmpty) {
        return true;
      }
      return project.name.toLowerCase().contains(query) ||
          project.description.toLowerCase().contains(query) ||
          project.notes.toLowerCase().contains(query) ||
          project.boardType.label.toLowerCase().contains(query);
    }).toList();

    switch (_sortOrder) {
      case ProjectSortOrder.recentlyUpdated:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case ProjectSortOrder.name:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case ProjectSortOrder.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case ProjectSortOrder.oldest:
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }
    return filtered;
  }

  Future<void> _openProjectActions(Project project) async {
    final action = await showModalBottomSheet<_ProjectAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit project'),
              onTap: () => Navigator.pop(context, _ProjectAction.edit),
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('Duplicate project'),
              onTap: () => Navigator.pop(context, _ProjectAction.duplicate),
            ),
            ListTile(
              leading: const Icon(Icons.ios_share_outlined),
              title: const Text('Export project'),
              onTap: () => Navigator.pop(context, _ProjectAction.export),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Delete project'),
              onTap: () => Navigator.pop(context, _ProjectAction.delete),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case _ProjectAction.edit:
        context.go(AppRoutes.projectEdit(project.id));
        break;
      case _ProjectAction.duplicate:
        await _duplicateProject(project);
        break;
      case _ProjectAction.export:
        await _exportProject(project);
        break;
      case _ProjectAction.delete:
        await _deleteProject(project);
        break;
    }
  }

  Future<void> _duplicateProject(Project project) async {
    try {
      final duplicate = await ref
          .read(projectRepositoryProvider)
          .duplicate(project.id);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Created "${duplicate.name}".')));
      }
    } catch (error, stackTrace) {
      _showOperationError('Could not duplicate project', error, stackTrace);
    }
  }

  Future<void> _exportProject(Project project) async {
    final includeCredentials = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export project'),
        content: const Text(
          'Connection credentials are encrypted on this device. '
          'Including them places them in readable JSON. Only do this if you '
          'trust the destination. Credentials are excluded by default.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Without credentials'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Include credentials'),
          ),
        ],
      ),
    );
    if (includeCredentials == null || !mounted) {
      return;
    }

    try {
      final status = await ref
          .read(projectFileServiceProvider)
          .exportProject(project.id, includeCredentials: includeCredentials);
      if (!mounted) {
        return;
      }
      final message = switch (status) {
        ProjectShareStatus.shared => 'Project shared.',
        ProjectShareStatus.dismissed => 'Share sheet closed.',
        ProjectShareStatus.unavailable =>
          'Sharing is not available on this device.',
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (error, stackTrace) {
      _showOperationError('Could not export project', error, stackTrace);
    }
  }

  Future<bool> _deleteProject(Project project) async {
    try {
      final snapshot = await ref
          .read(projectRepositoryProvider)
          .delete(project.id);
      if (snapshot == null) {
        return false;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted "${project.name}".'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => unawaited(_restoreProject(snapshot)),
            ),
          ),
        );
      }
      return true;
    } catch (error, stackTrace) {
      _showOperationError('Could not delete project', error, stackTrace);
      return false;
    }
  }

  Future<void> _restoreProject(DeletedProjectSnapshot snapshot) async {
    try {
      await ref.read(projectRepositoryProvider).restore(snapshot);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Project restored.')));
      }
    } catch (error, stackTrace) {
      _showOperationError('Could not restore project', error, stackTrace);
    }
  }

  Future<void> _importProject() async {
    setState(() => _isImporting = true);
    try {
      final result = await ref.read(projectFileServiceProvider).importProject();
      if (!mounted) {
        return;
      }
      switch (result) {
        case FailureResult(:final failure):
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
          break;
        case Success(:final value):
          if (value != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Imported "${value.name}".')),
            );
          }
          break;
      }
    } catch (error, stackTrace) {
      _showOperationError('Could not import project', error, stackTrace);
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  void _showOperationError(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    appLogger.e(message, error: error, stackTrace: stackTrace);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$message: $error')));
    }
  }

  IconData _projectIcon(String icon) {
    return switch (icon) {
      'developer_board' => Icons.developer_board_outlined,
      'directions_car' => Icons.directions_car_outlined,
      'sensors' => Icons.sensors_outlined,
      _ => Icons.memory,
    };
  }

  String _sortLabel(ProjectSortOrder order) {
    return switch (order) {
      ProjectSortOrder.recentlyUpdated => 'Recently updated',
      ProjectSortOrder.name => 'Name',
      ProjectSortOrder.newest => 'Newest',
      ProjectSortOrder.oldest => 'Oldest',
    };
  }
}

enum _ProjectAction { edit, duplicate, export, delete }
