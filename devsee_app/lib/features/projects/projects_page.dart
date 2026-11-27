import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/community_models.dart' as model;
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_card.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/section_header.dart';
import '../explore/explore_labels.dart' show technologyLabel;
import 'project_cover.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.onProjectSelected,
    required this.onCreate,
    this.createdProjectId,
  });

  final ValueChanged<String> onProjectSelected;
  final VoidCallback onCreate;
  final String? createdProjectId;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

enum _ProjectSection { mine, following, discover }

class _ProjectsPageState extends State<ProjectsPage> {
  final _scroll = ScrollController();
  _ProjectSection _section = _ProjectSection.discover;
  model.ProjectStatus? _status;

  @override
  void didUpdateWidget(ProjectsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.createdProjectId == oldWidget.createdProjectId ||
        widget.createdProjectId == null) {
      return;
    }
    _section = _ProjectSection.mine;
    _status = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final repository = DemoSessionScope.watch(context);
    final projects =
        repository
            .projects()
            .where((project) {
              if (_status != null && project.status != _status) return false;
              final mine = project.authorId == repository.currentUser.id;
              final following =
                  repository.isFollowingProject(project.id) ||
                  repository.isFollowing(project.authorId);
              return switch (_section) {
                _ProjectSection.mine => mine,
                _ProjectSection.following => !mine && following,
                _ProjectSection.discover => !mine && !following,
              };
            })
            .map(
              (project) => (
                project: project,
                updatedAt: repository.projectUpdatedAt(project.id),
              ),
            )
            .toList()
          ..sort((a, b) {
            final byDate = (b.updatedAt?.millisecondsSinceEpoch ?? 0).compareTo(
              a.updatedAt?.millisecondsSinceEpoch ?? 0,
            );
            return byDate == 0 ? a.project.id.compareTo(b.project.id) : byDate;
          });

    return SingleChildScrollView(
      key: const PageStorageKey('projects-scroll'),
      controller: _scroll,
      primary: false,
      padding: const EdgeInsets.fromLTRB(
        DevSeeSpace.lg,
        DevSeeSpace.xl,
        DevSeeSpace.lg,
        DevSeeSpace.section,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: DevSeeSpace.lg,
            runSpacing: DevSeeSpace.md,
            children: [
              SectionHeader(
                title: strings.navProjects,
                style: theme.textTheme.displaySmall,
              ),
              PrimaryButton(
                label: strings.projectsCreate,
                onPressed: widget.onCreate,
              ),
            ],
          ),
          const SizedBox(height: DevSeeSpace.xl),
          Wrap(
            spacing: DevSeeSpace.sm,
            runSpacing: DevSeeSpace.xs,
            children: [
              for (final section in _ProjectSection.values)
                ChoiceChip(
                  label: Text(switch (section) {
                    _ProjectSection.mine => strings.projectsMine,
                    _ProjectSection.following => strings.projectsFollowing,
                    _ProjectSection.discover => strings.projectsDiscover,
                  }),
                  selected: _section == section,
                  onSelected: (_) => setState(() => _section = section),
                ),
            ],
          ),
          const SizedBox(height: DevSeeSpace.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: DropdownButtonFormField<model.ProjectStatus>(
                key: ValueKey(widget.createdProjectId),
                initialValue: _status,
                isExpanded: true,
                itemHeight: null,
                decoration: InputDecoration(
                  labelText: strings.searchProjectStatus,
                ),
                items: [
                  DropdownMenuItem(child: Text(strings.searchAll)),
                  for (final status in model.ProjectStatus.values)
                    DropdownMenuItem(
                      value: status,
                      child: Text(projectStatusLabel(status, strings)),
                    ),
                ],
                onChanged: (status) => setState(() => _status = status),
              ),
            ),
          ),
          const SizedBox(height: DevSeeSpace.xl),
          if (projects.isEmpty)
            DevSeeCard(
              child: EmptyState(
                icon: Icons.folder_open_rounded,
                title: strings.projectsEmpty,
                description: _status == null
                    ? strings.projectsEmptySection
                    : strings.projectsEmptyFilter,
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = DevSeeSpace.lg;
                final minWidth =
                    MediaQuery.textScalerOf(context).scale(1) >= 1.5
                    ? 370
                    : 280;
                final maxColumns = projects.length >= 3 ? 3 : 2;
                final columns =
                    ((constraints.maxWidth + gap) / (minWidth + gap))
                        .floor()
                        .clamp(1, maxColumns);
                final width =
                    (constraints.maxWidth - (columns - 1) * gap) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final item in projects)
                      SizedBox(
                        width: width,
                        child: ProjectListCard(
                          key: ValueKey(item.project.id),
                          project: item.project,
                          updatedAt: item.updatedAt,
                          repository: repository,
                          onOpen: () =>
                              widget.onProjectSelected(item.project.id),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class ProjectListCard extends StatelessWidget {
  const ProjectListCard({
    super.key,
    required this.project,
    required this.updatedAt,
    required this.repository,
    required this.onOpen,
  });

  final model.Project project;
  final DateTime? updatedAt;
  final DemoRepository repository;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final creator = repository.userById(project.authorId)!;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        hint: strings.projectsOpen(project.title),
        child: InkWell(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProjectCover(
                project: project,
                aspectRatio: 2.35,
                image: repository.projectCover(project),
              ),
              Padding(
                padding: const EdgeInsets.all(DevSeeSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            project.title,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: DevSeeSpace.sm),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: DevSeeIcons.small,
                          color: DevSeeColors.secondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: DevSeeSpace.xs),
                    Text(strings.projectsCreator(creator.name), style: muted),
                    const SizedBox(height: DevSeeSpace.sm),
                    Text(
                      project.summary,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: DevSeeSpace.md),
                    Wrap(
                      spacing: DevSeeSpace.xs,
                      runSpacing: DevSeeSpace.xs,
                      children: [
                        for (final id in project.tagIds)
                          TechnologyTag(
                            label: technologyLabel(
                              repository.tagById(id)!,
                              strings,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: DevSeeSpace.lg),
                    const Divider(),
                    const SizedBox(height: DevSeeSpace.md),
                    Wrap(
                      spacing: DevSeeSpace.sm,
                      runSpacing: DevSeeSpace.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          label: projectStatusLabel(project.status, strings),
                          tone: projectStatusTone(project.status),
                        ),
                        Text(
                          updatedAt == null
                              ? strings.projectsNoDate
                              : strings.projectsUpdated(
                                  DateFormat.yMMMd(strings.localeName)
                                      .format(updatedAt!.toLocal()),
                                ),
                          style: muted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
