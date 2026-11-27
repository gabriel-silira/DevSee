import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/community_models.dart' as model;
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/user_avatar.dart';
import 'code_post_view.dart';

class FeedPostCard extends StatelessWidget {
  const FeedPostCard({
    super.key,
    required this.post,
    required this.repository,
    this.onOpen,
    this.onOpenComments,
    this.onOpenProject,
    this.onOpenAuthor,
    this.showAuthorFollow = true,
    this.preview = false,
  });

  final model.Post post;
  final DemoRepository repository;
  final VoidCallback? onOpen;
  final VoidCallback? onOpenComments;
  final ValueChanged<String>? onOpenProject;
  final ValueChanged<String>? onOpenAuthor;
  final bool showAuthorFollow;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final author = repository.userById(post.authorId)!;
    final project = repository.projectById(post.projectId ?? '');
    final comments = repository.commentsFor(post.id).length;
    final likes = preview ? post.likeCount : repository.likeCountFor(post.id);
    final liked = repository.isPostLiked(post.id);
    final saved = repository.isPostSaved(post.id);
    final following = repository.isFollowing(author.id);
    final number = NumberFormat.decimalPattern(strings.localeName);
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onOpenAuthor case final open?)
                IconButton(
                  tooltip: strings.profileOpen(author.name),
                  onPressed: () => open(author.id),
                  padding: EdgeInsets.zero,
                  icon: FeedAvatar(author: author),
                )
              else
                FeedAvatar(author: author),
              const SizedBox(width: DevSeeSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(author.name, style: theme.textTheme.titleSmall),
                    const SizedBox(height: DevSeeSpace.xs),
                    Wrap(
                      spacing: DevSeeSpace.sm,
                      children: [
                        Text(
                          '@${author.username}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                        Text(
                          DateFormat.MMMd(strings.localeName)
                              .add_jm()
                              .format(post.createdAt.toLocal()),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (showAuthorFollow &&
                  !preview &&
                  author.id != repository.currentUser.id)
                IconButton(
                  tooltip: following
                      ? strings.feedUnfollow(author.name)
                      : strings.feedFollow(author.name),
                  isSelected: following,
                  onPressed: () =>
                      repository.setFollowing(author.id, !following),
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  selectedIcon: const Icon(
                    Icons.person_remove_outlined,
                    color: DevSeeColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: DevSeeSpace.md),
          if (post.kind == model.PostKind.projectUpdate ||
              post.kind == model.PostKind.discussion) ...[
            Text(
              post.kind == model.PostKind.projectUpdate
                  ? strings.composeProjectUpdate
                  : strings.composeDiscussion,
              style: theme.textTheme.labelLarge?.copyWith(
                color: DevSeeColors.accent,
              ),
            ),
            const SizedBox(height: DevSeeSpace.xs),
          ],
          if (post.title case final title?) ...[
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: DevSeeSpace.xs),
          ],
          Text(post.body, style: theme.textTheme.bodyLarge),
          if (project != null) ...[
            const SizedBox(height: DevSeeSpace.sm),
            if (onOpenProject case final open?)
              TextButton.icon(
                onPressed: () => open(project.id),
                icon: const Icon(Icons.folder_outlined),
                label: Text(project.title),
              )
            else
              Row(
                children: [
                  const Icon(
                    Icons.folder_outlined,
                    size: DevSeeIcons.small,
                    color: DevSeeColors.secondary,
                  ),
                  const SizedBox(width: DevSeeSpace.xs),
                  Flexible(
                    child: Text(
                      project.title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: DevSeeColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
          ],
          if (post.image case final image?) ...[
            const SizedBox(height: DevSeeSpace.md),
            ClipRRect(
              borderRadius: DevSeeShape.control,
              child: AspectRatio(
                aspectRatio: image.aspectRatio,
                child: Image.asset(
                  image.assetPath,
                  fit: BoxFit.cover,
                  semanticLabel: switch (image) {
                    model.PostImage.rover => strings.feedRoverImage,
                    model.PostImage.irrigation => strings.feedPumpImage,
                  },
                ),
              ),
            ),
          ],
          if (post.tagIds.isNotEmpty) ...[
            const SizedBox(height: DevSeeSpace.md),
            Wrap(
              spacing: DevSeeSpace.sm,
              runSpacing: DevSeeSpace.sm,
              children: [
                for (final id in post.tagIds)
                  TechnologyTag(
                    label: switch (id) {
                      'robotics' => strings.feedRobotics,
                      'ai' => strings.feedAi,
                      _ => repository.tagById(id)!.label,
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onOpen == null)
            content
          else
            Semantics(
              button: true,
              hint: strings.feedOpenPost,
              child: InkWell(onTap: onOpen, child: content),
            ),
          if (post.code case final code?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: CodePostView(code: code),
            ),
          if (!preview) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DevSeeSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: DevSeeSpace.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _PostMetric(
                          icon: liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          label: strings.feedLikes(likes),
                          action: liked ? strings.feedUnlike : strings.feedLike,
                          count: number.format(likes),
                          selected: liked,
                          onPressed: () =>
                              repository.setPostLiked(post.id, !liked),
                        ),
                        if (onOpenComments case final openComments?)
                          _PostMetric(
                            icon: Icons.chat_bubble_outline_rounded,
                            label: strings.feedCommentCount(comments),
                            action: strings.feedOpenComments,
                            count: number.format(comments),
                            onPressed: openComments,
                          ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: strings.feedShare,
                    child: const Padding(
                      padding: EdgeInsets.all(DevSeeSpace.sm),
                      child: Icon(
                        Icons.share_outlined,
                        size: DevSeeIcons.small,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: saved ? strings.feedUnsave : strings.feedSave,
                    isSelected: saved,
                    onPressed: () => repository.setPostSaved(post.id, !saved),
                    icon: const Icon(
                      Icons.bookmark_border_rounded,
                      size: DevSeeIcons.small,
                    ),
                    selectedIcon: const Icon(
                      Icons.bookmark_rounded,
                      size: DevSeeIcons.small,
                      color: DevSeeColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class FeedAvatar extends StatelessWidget {
  const FeedAvatar({super.key, required this.author});

  final model.User author;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 42,
    child: UserAvatar(
      name: author.name,
      initials: UserAvatar.initialsFor(author.name),
      decorative: true,
    ),
  );
}

class _PostMetric extends StatelessWidget {
  const _PostMetric({
    required this.icon,
    required this.label,
    required this.action,
    required this.count,
    required this.onPressed,
    this.selected,
  });

  final IconData icon;
  final String label;
  final String action;
  final String count;
  final VoidCallback onPressed;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected == true
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: DevSeeIcons.small, color: color),
        const SizedBox(width: DevSeeSpace.xs),
        Text(count, style: theme.textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
    return Semantics(
      label: '$action. $label',
      toggled: selected,
      child: Tooltip(
        message: action,
        excludeFromSemantics: true,
        child: TextButton(
          onPressed: onPressed,
          style:
              TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: DevSeeSpace.xs),
              ).copyWith(
                side: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.focused)
                      ? DevSeeShape.focus
                      : null,
                ),
              ),
          child: ExcludeSemantics(child: content),
        ),
      ),
    );
  }
}
