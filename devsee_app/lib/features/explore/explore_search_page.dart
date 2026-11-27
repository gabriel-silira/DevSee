import 'package:flutter/material.dart';

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/community_search.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/community_models.dart' as model;
import '../../data/models/technology_category.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_card.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/devsee_text_field.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/section_header.dart';
import 'explore_labels.dart';

class ExploreSearchPage extends StatefulWidget {
  const ExploreSearchPage({
    super.key,
    required this.onBack,
    required this.onPostSelected,
    required this.onProjectSelected,
    required this.onDeveloperSelected,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onPostSelected;
  final ValueChanged<String> onProjectSelected;
  final ValueChanged<String> onDeveloperSelected;

  @override
  State<ExploreSearchPage> createState() => _ExploreSearchPageState();
}

class _ExploreSearchPageState extends State<ExploreSearchPage> {
  final _query = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();
  TechnologyCategory? _category;
  String? _technology;
  SearchContentType? _type;
  model.ProjectStatus? _status;

  CommunitySearchFilters get _filters => CommunitySearchFilters(
    category: _category,
    technologyId: _technology,
    contentType: _type,
    projectStatus: _status,
  );

  @override
  void initState() {
    super.initState();
    _query.addListener(_updateQuery);
  }

  void _updateQuery() => setState(() {});

  @override
  void dispose() {
    _query.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _showRelatedTechnology(String id) {
    _searchFocus.unfocus();
    _query.clear();
    setState(() {
      _technology = id;
      _type = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final filters = _filters;
    final ready = _query.text.trim().isEmpty && filters.isEmpty;
    final results = repository.search(_query.text, filters: filters);
    final hasResults =
        results.users.isNotEmpty ||
        results.projects.isNotEmpty ||
        results.technologies.isNotEmpty ||
        results.posts.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBack),
        title: Text(strings.searchTitle),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: DevSeeLayout.readingWidth,
            ),
            child: SingleChildScrollView(
              controller: _scroll,
              primary: false,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(DevSeeSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DevSeeTextField(
                    controller: _query,
                    focusNode: _searchFocus,
                    label: strings.searchLabel,
                    prefixIcon: Icons.search_rounded,
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: (_) => _searchFocus.unfocus(),
                    suffix: _query.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: strings.searchClear,
                            onPressed: () {
                              _query.clear();
                              _searchFocus.requestFocus();
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                  const SizedBox(height: DevSeeSpace.md),
                  _FilterColumns(
                    children: [
                      _Filter<TechnologyCategory>(
                        label: strings.searchCategory,
                        allLabel: strings.searchAll,
                        value: _category,
                        labels: {
                          for (final category in TechnologyCategory.values)
                            category: category.label(strings),
                        },
                        onChanged: (value) => setState(() => _category = value),
                      ),
                      _Filter<String>(
                        label: strings.searchTechnology,
                        allLabel: strings.searchAll,
                        value: _technology,
                        labels: {
                          for (final tag in repository.tags)
                            tag.id: technologyLabel(tag, strings),
                        },
                        onChanged: (value) =>
                            setState(() => _technology = value),
                      ),
                      _Filter<SearchContentType>(
                        label: strings.searchType,
                        allLabel: strings.searchAll,
                        value: _type,
                        labels: {
                          SearchContentType.developers:
                              strings.searchDevelopers,
                          SearchContentType.projects: strings.searchProjects,
                          SearchContentType.technologies:
                              strings.searchTechnologies,
                          SearchContentType.posts: strings.searchPosts,
                          SearchContentType.textPosts: strings.searchTextPosts,
                          SearchContentType.imagePosts:
                              strings.searchImagePosts,
                          SearchContentType.codePosts: strings.searchCodePosts,
                        },
                        onChanged: (value) => setState(() {
                          _type = value;
                          if (value != SearchContentType.projects) {
                            _status = null;
                          }
                        }),
                      ),
                      _Filter<model.ProjectStatus>(
                        label: strings.searchProjectStatus,
                        allLabel: strings.searchAll,
                        value: _status,
                        labels: {
                          for (final status in model.ProjectStatus.values)
                            status: projectStatusLabel(status, strings),
                        },
                        onChanged:
                            _type == null || _type == SearchContentType.projects
                            ? (value) => setState(() {
                                _status = value;
                                if (value != null) {
                                  _type = SearchContentType.projects;
                                }
                              })
                            : null,
                      ),
                    ],
                  ),
                  if (!filters.isEmpty)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () => setState(() {
                          _category = null;
                          _technology = null;
                          _type = null;
                          _status = null;
                        }),
                        child: Text(strings.searchClearFilters),
                      ),
                    ),
                  const SizedBox(height: DevSeeSpace.xl),
                  if (ready || !hasResults)
                    DevSeeCard(
                      child: EmptyState(
                        title: ready
                            ? strings.searchReady
                            : strings.searchEmpty,
                        description: ready
                            ? strings.searchReadyBody
                            : strings.searchEmptyBody,
                        icon: Icons.search_rounded,
                      ),
                    )
                  else
                    ..._resultSections(results, repository, strings),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _resultSections(
    CommunitySearchResult results,
    DemoRepository repository,
    AppLocalizations strings,
  ) => [
    if (results.users.isNotEmpty)
      _ResultGroup(
        title: strings.searchDevelopers,
        children: [
          for (final user in results.users)
            _ResultPreview(
              key: ValueKey(user.id),
              icon: Icons.person_outline_rounded,
              title: user.name,
              subtitle: '@${user.username}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.bio),
                  TextButton(
                    onPressed: () => widget.onDeveloperSelected(user.id),
                    child: Text(strings.profileOpen(user.name)),
                  ),
                ],
              ),
            ),
        ],
      ),
    if (results.projects.isNotEmpty)
      _ResultGroup(
        title: strings.searchProjects,
        children: [
          for (final project in results.projects)
            _ResultPreview(
              key: ValueKey(project.id),
              icon: Icons.folder_outlined,
              title: project.title,
              subtitle: projectStatusLabel(project.status, strings),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.summary),
                  const SizedBox(height: DevSeeSpace.sm),
                  Wrap(
                    spacing: DevSeeSpace.xs,
                    runSpacing: DevSeeSpace.xs,
                    children: [
                      for (final id in project.tagIds)
                        if (repository.tagById(id) case final tag?)
                          TechnologyTag(label: technologyLabel(tag, strings)),
                    ],
                  ),
                  TextButton(
                    onPressed: () => widget.onProjectSelected(project.id),
                    child: Text(strings.projectsOpen(project.title)),
                  ),
                ],
              ),
            ),
        ],
      ),
    if (results.technologies.isNotEmpty)
      _ResultGroup(
        title: strings.searchTechnologies,
        children: [
          for (final tag in results.technologies)
            _ResultPreview(
              key: ValueKey(tag.id),
              icon: Icons.memory_rounded,
              title: technologyLabel(tag, strings),
              subtitle: strings.explorePostCount(
                repository.posts(tagId: tag.id).length,
              ),
              child: SecondaryButton(
                label: strings.searchBrowseTechnology,
                onPressed: () => _showRelatedTechnology(tag.id),
              ),
            ),
        ],
      ),
    if (results.posts.isNotEmpty)
      _ResultGroup(
        title: strings.searchPosts,
        children: [
          for (final post in results.posts)
            Card(
              key: ValueKey(post.id),
              child: ListTile(
                leading: const Icon(Icons.article_outlined),
                title: Text(repository.userById(post.authorId)!.name),
                subtitle: Text(
                  post.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  _searchFocus.unfocus();
                  widget.onPostSelected(post.id);
                },
              ),
            ),
        ],
      ),
  ];
}

class _FilterColumns extends StatelessWidget {
  const _FilterColumns({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = DevSeeSpace.md;
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final minWidth = scale >= 1.5 ? 250 : 156;
      final fittingColumns = ((constraints.maxWidth + gap) / (minWidth + gap))
          .floor()
          .clamp(1, children.length);
      final columns = fittingColumns == 3 ? 2 : fittingColumns;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

class _Filter<T> extends StatelessWidget {
  const _Filter({
    required this.label,
    required this.allLabel,
    required this.value,
    required this.labels,
    required this.onChanged,
  });

  final String label;
  final String allLabel;
  final T? value;
  final Map<T, String> labels;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    initialValue: value,
    isExpanded: true,
    itemHeight: null,
    decoration: InputDecoration(labelText: label),
    items: [
      DropdownMenuItem<T>(child: Text(allLabel)),
      for (final entry in labels.entries)
        DropdownMenuItem<T>(value: entry.key, child: Text(entry.value)),
    ],
    selectedItemBuilder: (context) => [
      for (final text in [allLabel, ...labels.values])
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
    ],
    onChanged: onChanged,
  );
}

class _ResultGroup extends StatelessWidget {
  const _ResultGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: DevSeeSpace.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DevSeeSpace.sm,
      children: [
        SectionHeader(title: title),
        ...children,
      ],
    ),
  );
}

class _ResultPreview extends StatelessWidget {
  const _ResultPreview({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      expandedAlignment: AlignmentDirectional.centerStart,
      childrenPadding: const EdgeInsets.fromLTRB(
        DevSeeSpace.lg,
        0,
        DevSeeSpace.lg,
        DevSeeSpace.lg,
      ),
      children: [child],
    ),
  );
}
