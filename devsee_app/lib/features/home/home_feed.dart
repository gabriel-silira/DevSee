import 'package:flutter/material.dart';

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/community_models.dart' show Post;
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_wordmark.dart';
import 'feed_post_card.dart';

class HomeFeed extends StatelessWidget {
  const HomeFeed({
    super.key,
    required this.onPostSelected,
    required this.onCommentsSelected,
    required this.onProjectSelected,
    required this.onAuthorSelected,
    required this.onNotifications,
  });

  final ValueChanged<String> onPostSelected;
  final ValueChanged<String> onCommentsSelected;
  final ValueChanged<String> onProjectSelected;
  final ValueChanged<String> onAuthorSelected;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final posts = repository.posts();
    final following = posts
        .where((post) => repository.isFollowing(post.authorId))
        .toList(growable: false);
    final hasUnread = repository
        .notificationsFor(repository.currentUser.id)
        .any((notification) => !notification.isRead);
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DevSeeSpace.lg,
              vertical: DevSeeSpace.sm,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DevSeeWordmark(),
                  ),
                ),
                _HeaderIcon(
                  icon: Icons.search_rounded,
                  label: strings.feedSearch,
                ),
                _HeaderIcon(
                  icon: Icons.notifications_none_rounded,
                  label: strings.feedNotifications,
                  dot: hasUnread && repository.showUnreadBadge,
                  onPressed: onNotifications,
                ),
              ],
            ),
          ),
          TabBar(
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
            indicatorColor: theme.colorScheme.primary,
            dividerColor: DevSeeColors.divider,
            labelStyle: theme.textTheme.labelLarge,
            tabs: [
              Tab(child: Text(strings.feedForYou, textAlign: TextAlign.center)),
              Tab(
                child: Text(strings.feedFollowing, textAlign: TextAlign.center),
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _FeedList(
                  key: const PageStorageKey('for-you-feed'),
                  repository: repository,
                  posts: posts,
                  onPostSelected: onPostSelected,
                  onCommentsSelected: onCommentsSelected,
                  onProjectSelected: onProjectSelected,
                  onAuthorSelected: onAuthorSelected,
                ),
                _FeedList(
                  key: const PageStorageKey('following-feed'),
                  repository: repository,
                  posts: following,
                  onPostSelected: onPostSelected,
                  onCommentsSelected: onCommentsSelected,
                  onProjectSelected: onProjectSelected,
                  onAuthorSelected: onAuthorSelected,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedList extends StatelessWidget {
  const _FeedList({
    super.key,
    required this.repository,
    required this.posts,
    required this.onPostSelected,
    required this.onCommentsSelected,
    required this.onProjectSelected,
    required this.onAuthorSelected,
  });

  final DemoRepository repository;
  final List<Post> posts;
  final ValueChanged<String> onPostSelected;
  final ValueChanged<String> onCommentsSelected;
  final ValueChanged<String> onProjectSelected;
  final ValueChanged<String> onAuthorSelected;

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).feedEmpty));
    }
    return ListView.separated(
      primary: false,
      padding: const EdgeInsets.all(DevSeeSpace.lg),
      itemCount: posts.length,
      separatorBuilder: (_, _) => const SizedBox(height: DevSeeSpace.md),
      itemBuilder: (context, index) {
        final post = posts[index];
        return FeedPostCard(
          key: ValueKey(post.id),
          post: post,
          repository: repository,
          onOpen: () => onPostSelected(post.id),
          onOpenComments: () => onCommentsSelected(post.id),
          onOpenProject: onProjectSelected,
          onOpenAuthor: onAuthorSelected,
        );
      },
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.label,
    this.dot = false,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool dot;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    icon: Badge(
      isLabelVisible: dot,
      backgroundColor: DevSeeColors.accent,
      child: Icon(
        icon,
        color: onPressed == null ? DevSeeColors.secondaryText : null,
      ),
    ),
  );
}
