import 'package:flutter/material.dart';

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/community_models.dart' as model;
import '../../data/models/technology_category.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_card.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/user_avatar.dart';
import 'explore_labels.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.onPostSelected,
    required this.onSearch,
    required this.onProjectSelected,
    required this.onDeveloperSelected,
  });

  final ValueChanged<String> onPostSelected;
  final VoidCallback onSearch;
  final ValueChanged<String> onProjectSelected;
  final ValueChanged<String> onDeveloperSelected;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  static const _featuredProjectIds = ['tiny-rover', 'soil-signal'];
  static const _suggestedDeveloperIds = ['theo', 'ines', 'alma'];

  final _categoryResults = GlobalKey();
  TechnologyCategory? _selectedCategory;

  void _selectCategory(TechnologyCategory category) {
    setState(() {
      _selectedCategory = _selectedCategory == category ? null : category;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final results = _categoryResults.currentContext;
      if (results != null) Scrollable.ensureVisible(results);
    });
  }

  @override
  Widget build(BuildContext context) {
    final repository = DemoSessionScope.watch(context);
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final posts = repository.posts();
    final selected = _selectedCategory;
    final categoryPosts = selected == null
        ? const <model.Post>[]
        : posts.where(selected.matchesPost);
    final tagCounts = <String, int>{};
    for (final post in posts) {
      for (final tagId in post.tagIds) {
        tagCounts.update(tagId, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    final technologies =
        repository.tags.where((tag) => tagCounts.containsKey(tag.id)).toList()
          ..sort((a, b) {
            final byCount = tagCounts[b.id]!.compareTo(tagCounts[a.id]!);
            return byCount == 0 ? a.label.compareTo(b.label) : byCount;
          });

    return SingleChildScrollView(
      key: const PageStorageKey('explore-scroll'),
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
          SectionHeader(
            title: strings.navExplore,
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: DevSeeSpace.md),
          OutlinedButton.icon(
            onPressed: widget.onSearch,
            style: OutlinedButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
              foregroundColor: theme.colorScheme.onSurfaceVariant,
            ),
            icon: const Icon(Icons.search_rounded),
            label: Text(strings.searchLabel),
          ),
          const SizedBox(height: DevSeeSpace.xl),
          _ExploreSection(
            title: strings.exploreTrending,
            child: _ResponsiveCards(
              minWidth: 280,
              maxColumns: 2,
              children: [
                for (final id in _featuredProjectIds)
                  _ProjectCard(
                    project: repository.projectById(id)!,
                    onOpen: () => widget.onProjectSelected(id),
                    repository: repository,
                  ),
              ],
            ),
          ),
          _ExploreSection(
            title: strings.exploreDevelopers,
            child: _ResponsiveCards(
              minWidth: 245,
              maxColumns: 3,
              children: [
                for (final id in _suggestedDeveloperIds)
                  _DeveloperCard(
                    developer: repository.userById(id)!,
                    repository: repository,
                    onOpen: () => widget.onDeveloperSelected(id),
                  ),
              ],
            ),
          ),
          _ExploreSection(
            title: strings.exploreTechnologies,
            child: Wrap(
              spacing: DevSeeSpace.sm,
              runSpacing: DevSeeSpace.sm,
              children: [
                for (final tag in technologies)
                  _TechnologyCount(
                    label: technologyLabel(tag, strings),
                    count: tagCounts[tag.id]!,
                  ),
              ],
            ),
          ),
          _ExploreSection(
            title: strings.exploreRecommended,
            child: _postCards(posts.take(4), repository),
          ),
          _ExploreSection(
            title: strings.exploreCategories,
            child: _ResponsiveCards(
              minWidth: 128,
              maxColumns: 4,
              children: [
                for (final category in TechnologyCategory.values)
                  Semantics(
                    selected: selected == category,
                    child: OutlinedButton(
                      onPressed: () => _selectCategory(category),
                      style: OutlinedButton.styleFrom(
                        alignment: AlignmentDirectional.centerStart,
                        foregroundColor: theme.colorScheme.onSurface,
                        backgroundColor: selected == category
                            ? theme.colorScheme.primary.withValues(alpha: .14)
                            : theme.colorScheme.surface,
                        padding: const EdgeInsets.all(DevSeeSpace.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            category.icon,
                            color: category.color,
                            size: DevSeeIcons.small,
                          ),
                          const SizedBox(height: DevSeeSpace.sm),
                          Text(category.label(strings)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (selected != null)
            _ExploreSection(
              key: _categoryResults,
              title: strings.exploreCategoryResults(selected.label(strings)),
              child: categoryPosts.isEmpty
                  ? Text(
                      strings.exploreCategoryEmpty,
                      style: theme.textTheme.bodyMedium,
                    )
                  : _postCards(categoryPosts.take(4), repository),
            ),
        ],
      ),
    );
  }

  Widget _postCards(Iterable<model.Post> posts, DemoRepository repository) =>
      _ResponsiveCards(
        minWidth: 268,
        maxColumns: 2,
        children: [
          for (final post in posts)
            _PostPreview(
              key: ValueKey(post.id),
              post: post,
              author: repository.userById(post.authorId)!,
              onPressed: () => widget.onPostSelected(post.id),
            ),
        ],
      );
}

class _ExploreSection extends StatelessWidget {
  const _ExploreSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: DevSeeSpace.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: DevSeeSpace.md),
        child,
      ],
    ),
  );
}

class _ResponsiveCards extends StatelessWidget {
  const _ResponsiveCards({
    required this.minWidth,
    required this.maxColumns,
    required this.children,
  });

  final double minWidth;
  final int maxColumns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = DevSeeSpace.md;
      final width = constraints.maxWidth;
      final columns = ((width + gap) / (minWidth + gap)).floor().clamp(
        1,
        maxColumns,
      );
      final cardWidth = (width - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children)
            SizedBox(width: cardWidth, child: child),
        ],
      );
    },
  );
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.repository,
    required this.onOpen,
  });

  final model.Project project;
  final DemoRepository repository;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);
    final image = repository.projectCover(project);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (image != null)
              AspectRatio(
                aspectRatio: 2.15,
                child: Image.asset(
                  image.assetPath,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(DevSeeSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: DevSeeSpace.xs),
                  Text(
                    project.summary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  const _DeveloperCard({
    required this.developer,
    required this.repository,
    required this.onOpen,
  });

  final model.User developer;
  final DemoRepository repository;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);
    final following = repository.isFollowing(developer.id);
    return DevSeeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              UserAvatar(
                name: developer.name,
                initials: UserAvatar.initialsFor(developer.name),
                decorative: true,
              ),
              IconButton(
                tooltip: following
                    ? strings.feedUnfollow(developer.name)
                    : strings.feedFollow(developer.name),
                isSelected: following,
                onPressed: () =>
                    repository.setFollowing(developer.id, !following),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                selectedIcon: const Icon(
                  Icons.person_remove_outlined,
                  color: DevSeeColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: DevSeeSpace.sm),
          TextButton(
            onPressed: onOpen,
            style: TextButton.styleFrom(
              textStyle: theme.textTheme.titleSmall,
              alignment: AlignmentDirectional.centerStart,
              padding: EdgeInsets.zero,
            ),
            child: Text(developer.name),
          ),
          Text(
            '@${developer.username}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DevSeeSpace.sm),
          Text(developer.bio, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _TechnologyCount extends StatelessWidget {
  const _TechnologyCount({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DevSeeCard(
      padding: const EdgeInsets.symmetric(
        horizontal: DevSeeSpace.md,
        vertical: DevSeeSpace.sm,
      ),
      child: Wrap(
        spacing: DevSeeSpace.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          Text(
            AppLocalizations.of(context).explorePostCount(count),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PostPreview extends StatelessWidget {
  const _PostPreview({
    super.key,
    required this.post,
    required this.author,
    required this.onPressed,
  });

  final model.Post post;
  final model.User author;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        hint: AppLocalizations.of(context).feedOpenPost,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(DevSeeSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        author.name,
                        style: theme.textTheme.titleSmall,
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
                const SizedBox(height: DevSeeSpace.sm),
                Text(
                  post.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
