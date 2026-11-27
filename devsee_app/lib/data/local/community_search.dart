import '../models/community_models.dart';
import '../models/technology_category.dart';

enum SearchContentType {
  developers,
  projects,
  technologies,
  posts,
  textPosts,
  imagePosts,
  codePosts;

  bool get isPostFormat =>
      this == textPosts || this == imagePosts || this == codePosts;
}

class CommunitySearchFilters {
  const CommunitySearchFilters({
    this.category,
    this.technologyId,
    this.contentType,
    this.projectStatus,
  });

  final TechnologyCategory? category;
  final String? technologyId;
  final SearchContentType? contentType;
  final ProjectStatus? projectStatus;

  bool get isEmpty =>
      category == null &&
      technologyId == null &&
      contentType == null &&
      projectStatus == null;

  bool includes(SearchContentType type) =>
      (contentType == null ||
          contentType == type ||
          (type == SearchContentType.posts && contentType!.isPostFormat)) &&
      (projectStatus == null || type == SearchContentType.projects);
}

typedef CommunitySearchResult = ({
  List<Post> posts,
  List<Project> projects,
  List<User> users,
  List<TechnologyTag> technologies,
});

CommunitySearchResult searchCommunity(
  String query, {
  required CommunitySearchFilters filters,
  required List<Post> posts,
  required Map<String, Project> projects,
  required Map<String, User> users,
  required Map<String, TechnologyTag> technologies,
}) {
  final normalized = _normalize(query).trim();
  if (normalized.isEmpty && filters.isEmpty) {
    return (
      posts: const [],
      projects: const [],
      users: const [],
      technologies: const [],
    );
  }
  final terms = normalized.isEmpty
      ? const <String>[]
      : normalized.split(RegExp(r'\s+'));
  bool matches(Iterable<String> fields) {
    final text = _normalize(fields.join(' '));
    return terms.every(text.contains);
  }

  final category = filters.category;
  final technology = filters.technologyId;
  bool matchesTechnology(List<String> ids) =>
      technology == null || ids.contains(technology);
  final scopedPosts = posts
      .where(
        (post) =>
            (category == null || category.matchesPost(post)) &&
            matchesTechnology(post.tagIds),
      )
      .toList();
  final scopedProjects = projects.values
      .where(
        (project) =>
            (category == null || category.matchesProject(project, posts)) &&
            matchesTechnology(project.tagIds),
      )
      .toList();
  final eligibleAuthors = {
    ...scopedPosts.map((post) => post.authorId),
    ...scopedProjects.map((project) => project.authorId),
  };
  final eligibleTags = {
    ...?category?.tagIds,
    for (final post in scopedPosts) ...post.tagIds,
    for (final project in scopedProjects) ...project.tagIds,
  };

  Iterable<String> tagTerms(String id) sync* {
    final tag = technologies[id];
    if (tag == null) return;
    yield tag.label;
    if (id == 'ai') yield 'IA machine learning aprendizado de máquina';
    if (id == 'robotics') yield 'Robótica';
  }

  return (
    posts: filters.includes(SearchContentType.posts)
        ? List.unmodifiable(
            scopedPosts.where((post) {
              final matchesFormat = switch (filters.contentType) {
                SearchContentType.textPosts =>
                  post.code == null && post.image == null,
                SearchContentType.imagePosts => post.image != null,
                SearchContentType.codePosts => post.code != null,
                _ => true,
              };
              if (!matchesFormat) return false;
              final author = users[post.authorId];
              return matches([
                post.body,
                ?post.title,
                if (post.code case final code?) ...[
                  code.filename,
                  code.language,
                  code.source,
                ],
                if (author != null) ...[
                  author.name,
                  author.username,
                  '@${author.username}',
                ],
                if (projects[post.projectId] case final project?) project.title,
                ...post.tagIds.expand(tagTerms),
              ]);
            }),
          )
        : const [],
    projects: filters.includes(SearchContentType.projects)
        ? List.unmodifiable(
            scopedProjects.where(
              (project) =>
                  (filters.projectStatus == null ||
                      filters.projectStatus == project.status) &&
                  matches([
                    project.title,
                    project.summary,
                    ...project.tagIds.expand(tagTerms),
                  ]),
            ),
          )
        : const [],
    users: filters.includes(SearchContentType.developers)
        ? List.unmodifiable(
            users.values.where(
              (user) =>
                  (category == null && technology == null ||
                      eligibleAuthors.contains(user.id)) &&
                  matches([
                    user.name,
                    user.username,
                    '@${user.username}',
                    user.bio,
                  ]),
            ),
          )
        : const [],
    technologies: filters.includes(SearchContentType.technologies)
        ? List.unmodifiable(
            technologies.values.where(
              (tag) =>
                  (technology == null || technology == tag.id) &&
                  (category == null || eligibleTags.contains(tag.id)) &&
                  matches([...tagTerms(tag.id), tag.id]),
            ),
          )
        : const [],
  );
}

const _accentGroups = {
  'a': 'áàâãä',
  'c': 'ç',
  'e': 'éèêë',
  'i': 'íìîï',
  'n': 'ñ',
  'o': 'óòôõö',
  'u': 'úùûü',
  'y': 'ýÿ',
};

final _accents = {
  for (final entry in _accentGroups.entries)
    for (final accent in entry.value.split('')) accent: entry.key,
};

final _accentPattern = RegExp('[${_accents.keys.join()}]|[\u0300-\u036f]');

String _normalize(String value) => value.toLowerCase().replaceAllMapped(
  _accentPattern,
  (match) => _accents[match[0]] ?? '',
);
