import 'package:devsee_app/data/local/community_search.dart';
import 'package:devsee_app/data/local/demo_repository.dart';
import 'package:devsee_app/data/models/community_models.dart';
import 'package:devsee_app/data/models/technology_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DemoRepository repository;

  setUp(
    () => repository = DemoRepository(clock: () => DateTime.utc(2026, 11, 21)),
  );
  tearDown(() => repository.dispose());

  test(
    'matches developers, projects, technologies and posts as the query grows',
    () {
      final first = repository.search('In');
      final name = repository.search('  INES   VALENTE ');
      expect(first.users.map((user) => user.id), contains('ines'));
      expect(name.users.single.id, 'ines');
      expect(repository.search('@inesv').users.single.id, 'ines');
      expect(
        repository.search('caderno rio').projects.single.id,
        'river-notebook',
      );
      expect(
        repository.search('robo\u0301tica').technologies.single.id,
        'robotics',
      );
      expect(
        repository.search('aprendizado máquina').technologies.single.id,
        'ai',
      );
      expect(
        repository.search('button_debounce.ino').posts.single.id,
        'button-debounce',
      );
      expect(repository.search('leaf training').posts, isEmpty);
      expect(
        repository.search('tiny rover').posts.map((post) => post.projectId),
        everyElement('tiny-rover'),
      );
    },
  );

  test(
    'supports an empty query with active filters and combines four dimensions',
    () {
      final results = repository.search(
        '',
        filters: const CommunitySearchFilters(
          category: TechnologyCategory.iot,
          technologyId: 'esp32',
          contentType: SearchContentType.projects,
          projectStatus: ProjectStatus.inProgress,
        ),
      );
      expect(results.projects.single.id, 'soil-signal');
      expect(results.users, isEmpty);
      expect(results.posts, isEmpty);
      expect(results.technologies, isEmpty);
      final noMatch = repository.search(
        '',
        filters: const CommunitySearchFilters(
          category: TechnologyCategory.robotics,
          technologyId: 'esp32',
          contentType: SearchContentType.projects,
        ),
      );
      expect(noMatch.projects, isEmpty);
      expect(
        repository
            .search(
              '',
              filters: const CommunitySearchFilters(
                projectStatus: ProjectStatus.completed,
              ),
            )
            .projects
            .single
            .id,
        'river-notebook',
      );
      expect(
        repository
            .search(
              'rover',
              filters: const CommunitySearchFilters(
                projectStatus: ProjectStatus.completed,
                contentType: SearchContentType.posts,
              ),
            )
            .posts,
        isEmpty,
      );
    },
  );

  test(
    'uses shared category examples and authorship to filter related entities',
    () {
      const category = TechnologyCategory.design;
      final results = repository.search(
        '',
        filters: const CommunitySearchFilters(category: category),
      );
      expect(
        results.posts.map((post) => post.id),
        unorderedEquals(['keyboard-map', 'flutter-focus', 'web-link-labels']),
      );
      expect(
        results.projects.map((project) => project.id),
        unorderedEquals(['open-streets', 'tool-shelf']),
      );
      expect(
        results.users.map((user) => user.id),
        unorderedEquals(['theo', 'mina', 'alma']),
      );
      expect(
        results.technologies.map((tag) => tag.id),
        unorderedEquals(['flutter', 'react', 'web']),
      );

      final selected = repository.search(
        '',
        filters: const CommunitySearchFilters(
          category: TechnologyCategory.iot,
          technologyId: 'esp32',
          contentType: SearchContentType.developers,
        ),
      );
      expect(selected.users.single.id, 'lia');
    },
  );

  test('distinguishes empty result sets and includes new publications in the session', () {
    for (final query in ['  ', 'unknown search term']) {
      final results = repository.search(query);
      expect(results.posts, isEmpty);
      expect(results.projects, isEmpty);
      expect(results.users, isEmpty);
      expect(results.technologies, isEmpty);
    }
    final newPost = repository.publishPost(
      body: 'Nova configuração',
      tagIds: ['flutter'],
    );
    final results = repository.search(
      'configuracao',
      filters: const CommunitySearchFilters(
        category: TechnologyCategory.mobile,
        technologyId: 'flutter',
        contentType: SearchContentType.posts,
      ),
    );
    expect(results.posts.single, same(newPost));
    expect(() => results.posts.clear(), throwsUnsupportedError);
  });

  test('distinguishes text, image and code publication formats', () {
    final withCode = repository.search(
      '',
      filters: const CommunitySearchFilters(
        technologyId: 'arduino',
        contentType: SearchContentType.codePosts,
      ),
    );
    expect(withCode.posts.single.id, 'button-debounce');
    expect(withCode.projects, isEmpty);
    final withImage = repository.search(
      '',
      filters: const CommunitySearchFilters(
        category: TechnologyCategory.iot,
        contentType: SearchContentType.imagePosts,
      ),
    );
    expect(withImage.posts.map((post) => post.id), [
      'rover-repair',
      'pump-first-run',
    ]);
    final text = repository.search(
      'rover',
      filters: const CommunitySearchFilters(
        contentType: SearchContentType.textPosts,
      ),
    );
    expect(text.posts.single.id, 'rover-corner');
  });
}
