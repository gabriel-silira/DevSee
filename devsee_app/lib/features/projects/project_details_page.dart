import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/community_models.dart' as model;
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/section_header.dart';
import '../explore/explore_labels.dart';
import 'project_cover.dart';

class ProjectDetailsPage extends StatefulWidget {
  const ProjectDetailsPage({
    super.key,
    required this.projectId,
    required this.onBack,
    required this.onEdit,
    required this.onAddDevLog,
  });

  final String projectId;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final VoidCallback onAddDevLog;

  @override
  State<ProjectDetailsPage> createState() => _ProjectDetailsPageState();
}

class _ProjectDetailsPageState extends State<ProjectDetailsPage> {
  final _timeline = GlobalKey();
  final _timelineFocus = FocusNode(skipTraversal: true);

  @override
  void dispose() {
    _timelineFocus.dispose();
    super.dispose();
  }

  void _showTimeline() {
    final target = _timeline.currentContext;
    if (target == null) return;
    _timelineFocus.requestFocus();
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(target)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final project = repository.projectById(widget.projectId);
    final entries = repository.devLogFor(widget.projectId);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBack),
        title: Text(
          project == null ? strings.projectsMissing : strings.navProjects,
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              DevSeeLayout.gutter(constraints.maxWidth),
              DevSeeSpace.xl,
              DevSeeLayout.gutter(constraints.maxWidth),
              DevSeeSpace.section,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: DevSeeLayout.maxContentWidth,
                ),
                child: project == null
                    ? Text(strings.projectsMissingBody)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ProjectOverview(
                            project: project,
                            repository: repository,
                            onEdit: repository.canEditProject(widget.projectId)
                                ? widget.onEdit
                                : null,
                            onShowTimeline:
                                entries.isEmpty &&
                                    !repository.canAddDevLog(widget.projectId)
                                ? null
                                : _showTimeline,
                          ),
                          const SizedBox(height: DevSeeSpace.section),
                          const Divider(),
                          const SizedBox(height: DevSeeSpace.xxl),
                          Align(
                            alignment: AlignmentDirectional.topStart,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: DevSeeLayout.readingWidth,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Focus(
                                    key: _timeline,
                                    focusNode: _timelineFocus,
                                    child: Wrap(
                                      spacing: DevSeeSpace.lg,
                                      runSpacing: DevSeeSpace.sm,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        SectionHeader(
                                          title: strings.projectDevLogs,
                                        ),
                                        if (repository.canAddDevLog(
                                          widget.projectId,
                                        ))
                                          SecondaryButton(
                                            label: strings.manageAddDevLog,
                                            onPressed: widget.onAddDevLog,
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: DevSeeSpace.xl),
                                  if (entries.isEmpty)
                                    Text(strings.projectEmptyTimeline)
                                  else
                                    for (final (index, entry)
                                        in entries.indexed)
                                      _TimelineEntry(
                                        entry: entry,
                                        isLast: index == entries.length - 1,
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectOverview extends StatelessWidget {
  const _ProjectOverview({
    required this.project,
    required this.repository,
    required this.onShowTimeline,
    required this.onEdit,
  });

  final model.Project project;
  final DemoRepository repository;
  final VoidCallback? onShowTimeline;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final creator = repository.userById(project.authorId)!;
    final following = repository.isFollowingProject(project.id);
    final cover = ClipRRect(
      borderRadius: DevSeeShape.panel,
      child: ProjectCover(
        project: project,
        aspectRatio: 1.8,
        image: repository.projectCover(project),
        describeImage: true,
      ),
    );
    void toggleFollowing() =>
        repository.setFollowingProject(project.id, !following);

    final overview = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(project.title, style: theme.textTheme.displaySmall),
        ),
        const SizedBox(height: DevSeeSpace.sm),
        Text(
          strings.projectsCreator(creator.name),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DevSeeSpace.lg),
        Wrap(
          spacing: DevSeeSpace.sm,
          runSpacing: DevSeeSpace.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge(
              label: projectStatusLabel(project.status, strings),
              tone: projectStatusTone(project.status),
            ),
            if (project.category case final category?)
              Text(category.label(strings), style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: DevSeeSpace.lg),
        Text(
          project.description ?? project.summary,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: DevSeeSpace.md),
        Wrap(
          spacing: DevSeeSpace.xs,
          runSpacing: DevSeeSpace.xs,
          children: [
            for (final id in project.tagIds)
              if (repository.tagById(id) case final tag?)
                TechnologyTag(label: technologyLabel(tag, strings)),
          ],
        ),
        const SizedBox(height: DevSeeSpace.xl),
        Wrap(
          spacing: DevSeeSpace.sm,
          runSpacing: DevSeeSpace.sm,
          children: [
            if (onEdit != null)
              PrimaryButton(label: strings.manageEditProject, onPressed: onEdit)
            else
              PrimaryButton(
                label: following
                    ? strings.projectUnfollow
                    : strings.projectFollow,
                onPressed: toggleFollowing,
              ),
            if (onShowTimeline != null)
              SecondaryButton(
                label: strings.projectViewDevLogs,
                onPressed: onShowTimeline,
              ),
          ],
        ),
        if (project.links.isNotEmpty) ...[
          const SizedBox(height: DevSeeSpace.md),
          Wrap(
            spacing: DevSeeSpace.sm,
            children: [
              for (final link in project.links)
                TextButton.icon(
                  onPressed: () => _showLink(context, link),
                  icon: const Icon(Icons.link_rounded),
                  label: Text(_linkLabel(link.kind, strings)),
                ),
            ],
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          DevSeeLayout.isWide(constraints.maxWidth) &&
              MediaQuery.textScalerOf(context).scale(1) < 1.5
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: overview),
                const SizedBox(width: DevSeeSpace.xxl),
                Expanded(child: cover),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cover,
                const SizedBox(height: DevSeeSpace.xl),
                overview,
              ],
            ),
    );
  }

  void _showLink(BuildContext context, model.ProjectLink link) {
    final strings = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(_linkLabel(link.kind, strings)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.projectDemoLinkBody),
            const SizedBox(height: DevSeeSpace.md),
            SelectableText(link.address),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  String _linkLabel(model.ProjectLinkKind kind, AppLocalizations strings) =>
      switch (kind) {
        model.ProjectLinkKind.demo => strings.projectDemoLink,
        model.ProjectLinkKind.source => strings.projectSourceLink,
      };
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.entry, required this.isLast});

  final model.DevLogEntry entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stage = devLogStageLabel(entry.stage, strings);
    return Stack(
      children: [
        if (!isLast)
          const PositionedDirectional(
            start: 6,
            top: 14,
            bottom: 0,
            width: 1,
            child: ColoredBox(color: DevSeeColors.divider),
          ),
        const PositionedDirectional(
          start: 0,
          top: DevSeeSpace.xs,
          child: Icon(Icons.trip_origin, color: DevSeeColors.accent, size: 13),
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: DevSeeSpace.xl,
            bottom: isLast ? 0 : DevSeeSpace.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: DevSeeSpace.md,
                runSpacing: DevSeeSpace.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    DateFormat.yMMMd(strings.localeName)
                        .format(entry.createdAt.toLocal()),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    stage,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: DevSeeColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DevSeeSpace.sm),
              Semantics(
                header: true,
                child: Text(entry.title, style: theme.textTheme.titleLarge),
              ),
              const SizedBox(height: DevSeeSpace.xs),
              Text(entry.body, style: theme.textTheme.bodyMedium),
              if (entry.image case final image?) ...[
                const SizedBox(height: DevSeeSpace.md),
                ClipRRect(
                  borderRadius: DevSeeShape.control,
                  child: AspectRatio(
                    aspectRatio: 2.15,
                    child: ProjectPhoto(image: image),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
