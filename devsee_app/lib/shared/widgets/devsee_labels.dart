import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../data/models/community_models.dart'
    show DevLogStage, ProjectStatus;
import '../../l10n/generated/app_localizations.dart';

String projectStatusLabel(ProjectStatus status, AppLocalizations strings) =>
    switch (status) {
      ProjectStatus.planning => strings.projectsPlanning,
      ProjectStatus.inProgress => strings.searchInProgress,
      ProjectStatus.paused => strings.projectsPaused,
      ProjectStatus.completed => strings.searchCompleted,
    };

StatusTone projectStatusTone(ProjectStatus status) => switch (status) {
  ProjectStatus.planning || ProjectStatus.paused => StatusTone.neutral,
  ProjectStatus.inProgress => StatusTone.active,
  ProjectStatus.completed => StatusTone.success,
};

String devLogStageLabel(DevLogStage stage, AppLocalizations strings) =>
    switch (stage) {
      DevLogStage.planning => strings.projectsPlanning,
      DevLogStage.prototyping => strings.devLogPrototyping,
      DevLogStage.implementation => strings.devLogImplementation,
      DevLogStage.testing => strings.devLogTesting,
      DevLogStage.review => strings.devLogReview,
    };

class TechnologyTag extends StatelessWidget {
  const TechnologyTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _Label(
      label: label,
      foreground: colors.onSurface,
      background: colors.surface,
    );
  }
}

enum StatusTone { neutral, active, success }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
  });

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (foreground, icon) = switch (tone) {
      StatusTone.neutral => (colors.onSurfaceVariant, Icons.circle_outlined),
      StatusTone.active => (colors.primary, Icons.timelapse),
      StatusTone.success => (colors.secondary, Icons.check_circle_outline),
    };
    return _Label(
      label: label,
      foreground: foreground,
      background: colors.surface,
      icon: icon,
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      border: const Border.fromBorderSide(DevSeeShape.border),
      borderRadius: DevSeeShape.control,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DevSeeSpace.md,
        vertical: DevSeeSpace.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: foreground, size: DevSeeIcons.small),
            const SizedBox(width: DevSeeSpace.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    ),
  );
}
