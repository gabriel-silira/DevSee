import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/community_models.dart' as model;
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/user_avatar.dart';
import '../explore/explore_labels.dart' show technologyLabel;
import '../home/feed_post_card.dart';
import '../projects/projects_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.userId,
    this.onBack,
    this.onSettings,
    required this.onEdit,
    required this.onPost,
    required this.onComments,
    required this.onProject,
  });

  final String? userId;
  final VoidCallback? onBack;
  final VoidCallback? onSettings;
  final VoidCallback onEdit;
  final ValueChanged<String> onPost;
  final ValueChanged<String> onComments;
  final ValueChanged<String> onProject;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final id = widget.userId ?? repository.currentUser.id;
    final user = repository.userById(id);
    final content = user == null
        ? Padding(
            padding: const EdgeInsets.all(DevSeeSpace.xl),
            child: Text(strings.profileMissingBody),
          )
        : _buildContent(user, repository, strings);
    if (widget.onBack == null) return content;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBack),
        title: Text(user == null ? strings.profileMissing : strings.navProfile),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: DevSeeLayout.readingWidth,
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    model.User user,
    DemoRepository repository,
    AppLocalizations strings,
  ) {
    final posts = repository.posts(authorId: user.id);
    final projects = repository.projects(authorId: user.id);
    const inset = EdgeInsets.symmetric(horizontal: DevSeeSpace.lg);
    return DefaultTabController(
      length: 3,
      child: CustomScrollView(
        primary: false,
        slivers: [
          SliverPadding(
            padding: inset.add(const EdgeInsets.only(top: DevSeeSpace.xl)),
            sliver: SliverToBoxAdapter(
              child: _ProfileHeader(
                user: user,
                projectCount: projects.length,
                repository: repository,
                onEdit: widget.onEdit,
                onSettings: widget.onSettings,
              ),
            ),
          ),
          SliverPadding(
            padding: inset.add(const EdgeInsets.only(top: DevSeeSpace.xl)),
            sliver: SliverToBoxAdapter(
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                onTap: (index) => setState(() => _tab = index),
                tabs: [
                  Tab(text: strings.profilePosts),
                  Tab(text: strings.profileProjects),
                  Tab(text: strings.profileAbout),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: inset.add(
              const EdgeInsets.only(
                top: DevSeeSpace.lg,
                bottom: DevSeeSpace.section,
              ),
            ),
            sliver: switch (_tab) {
              0 when posts.isNotEmpty => SliverList.separated(
                itemCount: posts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: DevSeeSpace.md),
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return FeedPostCard(
                    key: ValueKey(post.id),
                    post: post,
                    repository: repository,
                    showAuthorFollow: false,
                    onOpen: () => widget.onPost(post.id),
                    onOpenComments: () => widget.onComments(post.id),
                    onOpenProject: widget.onProject,
                  );
                },
              ),
              1 when projects.isNotEmpty => SliverList.separated(
                itemCount: projects.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: DevSeeSpace.md),
                itemBuilder: (context, index) {
                  final project = projects[index];
                  return ProjectListCard(
                    key: ValueKey(project.id),
                    project: project,
                    updatedAt: repository.projectUpdatedAt(project.id),
                    repository: repository,
                    onOpen: () => widget.onProject(project.id),
                  );
                },
              ),
              2 => SliverToBoxAdapter(
                child: _ProfileAbout(user: user, repository: repository),
              ),
              1 => SliverToBoxAdapter(child: Text(strings.profileNoProjects)),
              _ => SliverToBoxAdapter(child: Text(strings.profileNoPosts)),
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.user,
    required this.projectCount,
    required this.repository,
    required this.onEdit,
    required this.onSettings,
  });

  final model.User user;
  final int projectCount;
  final DemoRepository repository;
  final VoidCallback onEdit;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mine = user.id == repository.currentUser.id;
    final followed = repository.isFollowing(user.id);
    final format = NumberFormat.decimalPattern(strings.localeName);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final action = mine
        ? SecondaryButton(label: strings.profileEdit, onPressed: onEdit)
        : PrimaryButton(
            label: followed ? strings.profileUnfollow : strings.profileFollow,
            onPressed: () => repository.setFollowing(user.id, !followed),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: DevSeeSpace.lg,
          runSpacing: DevSeeSpace.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            UserAvatar(
              name: user.name,
              initials: UserAvatar.initialsFor(user.name),
              size: 72,
              decorative: true,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(user.name, style: theme.textTheme.displaySmall),
                ),
                const SizedBox(height: DevSeeSpace.xs),
                Text('@${user.username}', style: muted),
              ],
            ),
          ],
        ),
        const SizedBox(height: DevSeeSpace.md),
        Text(
          user.bio.isEmpty ? strings.profileNoBio : user.bio,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: DevSeeSpace.lg),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: DevSeeSpace.xl,
          runSpacing: DevSeeSpace.sm,
          children: [
            for (final (label, value) in [
              (strings.profileFollowers, repository.followerCountFor(user.id)),
              (strings.profileFollowing, repository.followingCountFor(user.id)),
              (strings.profileProjects, projectCount),
            ])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(format.format(value), style: theme.textTheme.titleLarge),
                  Text(label, style: muted),
                ],
              ),
            action,
            if (mine && onSettings != null)
              IconButton(
                tooltip: strings.navSettings,
                onPressed: onSettings,
                icon: const Icon(Icons.settings_outlined),
              ),
          ],
        ),
      ],
    );
  }
}

class _ProfileAbout extends StatelessWidget {
  const _ProfileAbout({required this.user, required this.repository});

  final model.User user;
  final DemoRepository repository;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: strings.profileFavorites),
        const SizedBox(height: DevSeeSpace.sm),
        if (user.favoriteTagIds.isEmpty)
          Text(strings.profileNoFavorites)
        else
          Wrap(
            spacing: DevSeeSpace.sm,
            runSpacing: DevSeeSpace.sm,
            children: [
              for (final id in user.favoriteTagIds)
                if (repository.tagById(id) case final tag?)
                  TechnologyTag(label: technologyLabel(tag, strings)),
            ],
          ),
        const SizedBox(height: DevSeeSpace.xl),
        if (user.github.isEmpty && user.website.isEmpty)
          Text(strings.profileNoLinks)
        else
          Wrap(
            spacing: DevSeeSpace.sm,
            runSpacing: DevSeeSpace.sm,
            children: [
              if (user.github.isNotEmpty)
                _ProfileLink(
                  label: strings.profileGitHub,
                  address: user.github,
                ),
              if (user.website.isNotEmpty)
                _ProfileLink(
                  label: strings.profileWebsite,
                  address: user.website,
                ),
            ],
          ),
      ],
    );
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({required this.label, required this.address});

  final String label;
  final String address;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.link_rounded),
    label: Text(label),
    onPressed: () => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context).profileLinkExample),
            const SizedBox(height: DevSeeSpace.sm),
            SelectableText(address),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    ),
  );
}
