import 'package:devsee_app/data/local/demo_repository.dart';
import 'package:devsee_app/data/models/community_models.dart';
import 'package:devsee_app/data/models/demo_preferences.dart';
import 'package:devsee_app/data/models/technology_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DemoRepository repository;
  final now = DateTime.utc(2026, 11, 21, 13);

  setUp(() => repository = DemoRepository(clock: () => now));
  tearDown(() => repository.dispose());

  test('notifications and demo preferences stay within the session', () {
    final mine = repository.notificationsFor('lia');
    expect(
      mine.map((item) => item.kind).toSet(),
      NotificationKind.values.toSet(),
    );
    final peer = repository.notificationsFor('maya').single;
    var changes = 0;
    repository.addListener(() => changes++);
    repository.markAllNotificationsRead();
    repository.markAllNotificationsRead();
    expect(changes, 1);
    expect(
      repository.notificationsFor('lia').every((item) => item.isRead),
      isTrue,
    );
    expect(repository.notificationsFor('maya').single, same(peer));

    repository.setDemoBlocked('samir', true);
    expect(repository.demoBlockedIds, {'samir'});
    expect(repository.isFollowing('samir'), isTrue);
    repository.setDemoBlocked('samir', false);
    expect(repository.demoBlockedIds, isEmpty);
    expect(() => repository.setDemoBlocked('lia', true), throwsArgumentError);
    expect(repository.recordDemoReport('samir', DemoReportReason.spam), isTrue);
    expect(
      repository.recordDemoReport('samir', DemoReportReason.spam),
      isFalse,
    );
    expect(
      () => repository.recordDemoReport('unknown', DemoReportReason.other),
      throwsArgumentError,
    );
    repository.setLanguagePreference(DemoLanguage.portugueseBrazil);
    repository.setProfileVisibility(DemoProfileVisibility.followers);
    repository.setShowUnreadBadge(false);

    final fresh = DemoRepository();
    addTearDown(fresh.dispose);
    expect(fresh.notificationsFor('lia').any((item) => !item.isRead), isTrue);
    expect(fresh.languagePreference, isNull);
    expect(fresh.profileVisibility, DemoProfileVisibility.everyone);
    expect(fresh.showUnreadBadge, isTrue);
    expect(fresh.demoReportCount, 0);
  });

  test('project management shares state and resets with a new session', () {
    Project save({String? id, String title = '  Workshop map  '}) =>
        repository.saveProject(
          projectId: id,
          title: title,
          description: '  A local map prototype.  ',
          category: TechnologyCategory.openSource,
          tagIds: ['react', 'react'],
          status: ProjectStatus.planning,
        );

    expect(() => save(title: ' '), throwsArgumentError);
    expect(() => save(id: 'soil-signal'), throwsArgumentError);
    final project = save();
    expect(project.title, 'Workshop map');
    expect(project.tagIds, ['react']);
    expect(repository.projectUpdatedAt(project.id), now);
    expect(
      repository.projects(authorId: repository.currentUser.id),
      contains(project),
    );
    final edited = save(id: project.id, title: 'Workshop directory');
    expect(edited.id, project.id);
    expect(
      repository.search('workshop directory').projects.single,
      same(edited),
    );

    expect(
      () => repository.addDevLog(
        projectId: 'open-streets',
        title: 'Foreign update',
        body: 'Body',
        date: now,
        stage: DevLogStage.planning,
      ),
      throwsArgumentError,
    );
    final entry = repository.addDevLog(
      projectId: project.id,
      title: 'Prototype',
      body: 'First working map',
      date: now,
      stage: DevLogStage.prototyping,
    );
    expect(repository.devLogFor(edited.id), [entry]);
    final fresh = DemoRepository();
    addTearDown(fresh.dispose);
    expect(fresh.projectById(project.id), isNull);
    expect(fresh.devLogFor(project.id), isEmpty);
  });

  test('fixtures have unique IDs, valid relationships and diverse content', () {
    final users = repository.users;
    final posts = repository.posts();
    final projects = repository.projects();
    final tags = repository.tags;
    expect(users, hasLength(8));
    expect(posts, hasLength(12));
    expect(projects, hasLength(6));
    expect(
      users.map((user) => user.username.toLowerCase()).toSet(),
      hasLength(8),
    );
    expect(
      tags.map((tag) => tag.label),
      unorderedEquals([
        'Flutter',
        'React',
        'Python',
        'Arduino',
        'ESP32',
        'Robotics',
        'AI',
        'Web',
      ]),
    );
    expect(
      posts.expand((post) => post.tagIds).toSet(),
      containsAll(tags.map((tag) => tag.id)),
    );
    expect(posts.map((post) => post.authorId).toSet(), hasLength(8));
    expect(
      posts.any((post) => post.projectId == null && post.code == null),
      isTrue,
    );
    expect(posts.where((post) => post.code != null), hasLength(3));

    for (final project in projects) {
      expect(repository.projectById(project.id), same(project));
      expect(repository.userById(project.authorId), isNotNull);
      expect(project.tagIds.map(repository.tagById), everyElement(isNotNull));
      final log = repository.devLogFor(project.id);
      expect(log, isNotEmpty);
      expect(log.map((entry) => entry.id).toSet(), hasLength(log.length));
      for (final entry in log) {
        expect(entry.projectId, project.id);
        expect(repository.userById(entry.authorId), isNotNull);
        expect(entry.createdAt.isUtc, isTrue);
      }
    }

    final allComments = posts.expand((post) => repository.commentsFor(post.id));
    expect(allComments.map((comment) => comment.id).toSet(), hasLength(8));
    for (final post in posts) {
      expect(repository.postById(post.id), same(post));
      expect(repository.userById(post.authorId), isNotNull);
      expect(post.tagIds.map(repository.tagById), everyElement(isNotNull));
      if (post.projectId case final id?) {
        expect(repository.projectById(id), isNotNull);
      }
      for (final comment in repository.commentsFor(post.id)) {
        expect(repository.userById(comment.authorId), isNotNull);
        expect(comment.createdAt.isBefore(post.createdAt), isFalse);
      }
    }

    final notices = users.expand(
      (user) => repository.notificationsFor(user.id),
    );
    expect(notices.map((notice) => notice.id).toSet(), hasLength(9));
    for (final notice in notices) {
      expect(repository.userById(notice.actorId), isNotNull);
      final target = switch (notice.kind.target) {
        NotificationTarget.post => repository.postById(notice.targetId),
        NotificationTarget.project => repository.projectById(notice.targetId),
        NotificationTarget.profile => repository.userById(notice.targetId),
      };
      expect(target, isNotNull);
    }
  });

  test('model tag lists are defensive copies and reads return snapshots', () {
    final tags = ['esp32'];
    final post = Post(
      id: 'test-post',
      authorId: 'lia',
      body: 'Test fixture',
      createdAt: now,
      tagIds: tags,
    );
    final project = Project(
      id: 'test-project',
      authorId: 'lia',
      title: 'Test fixture',
      summary: 'Test project',
      status: ProjectStatus.inProgress,
      tagIds: tags,
    );
    tags.add('arduino');
    expect(post.tagIds, ['esp32']);
    expect(project.tagIds, ['esp32']);
    expect(() => post.tagIds.add('web'), throwsUnsupportedError);
    expect(() => project.tagIds.clear(), throwsUnsupportedError);
    expect(() => repository.posts().clear(), throwsUnsupportedError);
    expect(() => repository.users.clear(), throwsUnsupportedError);
  });

  test(
    'queries find related data, handle missing IDs and order recent entries',
    () {
      expect(repository.userById('missing'), isNull);
      expect(repository.postById('missing'), isNull);
      expect(repository.projectById('missing'), isNull);
      expect(repository.tagById('missing'), isNull);
      expect(repository.devLogFor('missing'), isEmpty);
      expect(repository.commentsFor('missing'), isEmpty);
      expect(repository.devLogFor('soil-signal').map((entry) => entry.id), [
        'soil-flutter',
        'soil-pump',
        'soil-esp32',
        'soil-baseline',
      ]);
      expect(repository.posts().first.id, 'rover-repair');
      expect(repository.notificationsFor('lia').first.id, 'notice-rover');
      expect(
        repository.posts(tagId: 'flutter').map((post) => post.projectId),
        everyElement('tool-shelf'),
      );
      expect(repository.projects(authorId: 'lia').single.id, 'soil-signal');
      expect(
        repository.search('  FLUTTER  ').projects.map((project) => project.id),
        unorderedEquals(['soil-signal', 'tool-shelf']),
      );
      expect(repository.search('median()').posts.single.id, 'river-median');
      expect(repository.search('INÊS').users.single.id, 'ines');
      for (final term in ['   ', 'unmatched987']) {
        final result = repository.search(term);
        expect(result.posts, isEmpty);
        expect(result.projects, isEmpty);
        expect(result.users, isEmpty);
      }
    },
  );

  test('publication is visible through feed, project, profile and search', () {
    var changes = 0;
    repository.addListener(() => changes++);
    final initial = repository.posts();
    final code = (
      filename: 'samples.dart',
      language: 'dart',
      source: 'final samples = [1, 2];',
    );
    final post = repository.publishPost(
      body: '  Sensor matrix experiment  ',
      projectId: 'soil-signal',
      tagIds: ['esp32', 'esp32'],
      code: code,
    );
    expect(changes, 1);
    expect(post.authorId, repository.currentUser.id);
    expect(post.createdAt, now);
    expect(post.body, 'Sensor matrix experiment');
    expect(post.tagIds, ['esp32']);
    expect(post.code, code);
    expect(repository.postById(post.id), same(post));
    expect(repository.posts().first, same(post));
    expect(repository.posts(authorId: post.authorId).first, same(post));
    expect(repository.posts(projectId: 'soil-signal').first, same(post));
    expect(repository.search('SENSOR MATRIX').posts.single, same(post));
    expect(initial, hasLength(12));

    final second = repository.publishPost(body: 'Next sample');
    expect(second.id, isNot(post.id));
    expect(repository.posts().first, same(second));
  });

  test('comments and notification changes are committed before notifying', () {
    var changes = 0;
    final before = repository.commentsFor('offline-list').length;
    final previousInbox = repository.notificationsFor('mina');
    repository.addListener(() {
      changes++;
      if (changes == 1) {
        expect(repository.commentsFor('offline-list'), hasLength(before + 1));
        expect(
          repository.notificationsFor('mina'),
          hasLength(previousInbox.length + 1),
        );
      }
    });
    final comment = repository.addComment(
      postId: 'offline-list',
      body: '  Useful grouping  ',
    );
    expect(comment.authorId, repository.currentUser.id);
    expect(comment.body, 'Useful grouping');
    expect(repository.commentsFor('offline-list').first, same(comment));
    final notice = repository.notificationsFor('mina').first;
    expect(notice.actorId, repository.currentUser.id);
    expect(notice.targetId, comment.postId);
    expect(notice.kind, NotificationKind.comment);
    expect(notice.isRead, isFalse);

    final original = repository.notificationsFor('lia').first;
    repository.markNotificationRead(original.id);
    expect(repository.notificationsFor('lia').first.isRead, isTrue);
    expect(original.isRead, isFalse);
    repository.markNotificationRead(original.id);
    expect(changes, 2);
  });

  test('invalid writes leave state and listeners untouched', () {
    var changes = 0;
    repository.addListener(() => changes++);
    for (final write in [
      () => repository.publishPost(body: ' '),
      () => repository.publishPost(body: 'Test', projectId: 'missing'),
      () => repository.publishPost(body: 'Test', tagIds: ['missing']),
      () => repository.publishPost(
        body: 'Test',
        code: (filename: 'samples.dart', language: 'dart', source: ' '),
      ),
      () => repository.addComment(postId: 'missing', body: 'Test'),
      () => repository.addComment(postId: 'offline-list', body: ' '),
      () => repository.markNotificationRead('missing'),
      () => repository.markNotificationRead('notice-leaf'),
    ]) {
      expect(write, throwsArgumentError);
    }
    expect(changes, 0);
    expect(repository.posts(), hasLength(12));
    expect(repository.commentsFor('offline-list'), hasLength(1));
  });

  test('a fresh session restores posts, comments and notification state', () {
    final post = repository.publishPost(body: 'Temporary post');
    repository.addComment(postId: 'offline-list', body: 'Temporary reply');
    repository.markNotificationRead('notice-pump');
    final fresh = DemoRepository();
    addTearDown(fresh.dispose);
    expect(fresh.postById(post.id), isNull);
    expect(fresh.posts(), hasLength(12));
    expect(fresh.commentsFor('offline-list'), hasLength(1));
    expect(fresh.notificationsFor('mina'), isEmpty);
    expect(
      fresh
          .notificationsFor('lia')
          .firstWhere((notice) => notice.id == 'notice-pump')
          .isRead,
      isFalse,
    );
  });

  test('likes and saves update once per change and reset with the session', () {
    const id = 'rover-repair';
    final count = repository.likeCountFor(id);
    var changes = 0;
    repository.addListener(() => changes++);

    repository.setPostLiked(id, true);
    repository.setPostLiked(id, true);
    expect(repository.isPostLiked(id), isTrue);
    expect(repository.likeCountFor(id), count + 1);
    expect(repository.postById(id)!.likeCount, count);
    repository.setPostSaved(id, true);
    repository.setPostSaved(id, true);
    expect(repository.savedPosts().single.id, id);
    expect(changes, 2);

    final fresh = DemoRepository();
    addTearDown(fresh.dispose);
    expect(fresh.isPostLiked(id), isFalse);
    expect(fresh.savedPosts(), isEmpty);
    repository.setPostLiked(id, false);
    repository.setPostSaved(id, false);
    expect(repository.likeCountFor(id), count);
    expect(repository.isPostSaved(id), isFalse);
    expect(changes, 4);
    expect(() => repository.setPostLiked('missing', true), throwsArgumentError);
    expect(() => repository.setPostSaved('missing', true), throwsArgumentError);
    expect(changes, 4);
  });

  test('following preserves fixtures and rejects unknown users and self', () {
    var changes = 0;
    repository.addListener(() => changes++);
    final original = repository.followingIds;
    expect(repository.isFollowing('rafa'), isTrue);
    expect(repository.isFollowing('theo'), isFalse);
    repository.setFollowing('rafa', false);
    repository.setFollowing('rafa', false);
    repository.setFollowing('theo', true);
    expect(repository.followingIds, contains('theo'));
    expect(repository.followingIds, isNot(contains('rafa')));
    expect(original, contains('rafa'));
    expect(changes, 2);
    expect(() => repository.setFollowing('missing', true), throwsArgumentError);
    expect(
      () => repository.setFollowing(repository.currentUser.id, true),
      throwsArgumentError,
    );
    expect(changes, 2);
    final fresh = DemoRepository();
    addTearDown(fresh.dispose);
    expect(fresh.followingIds, original);
  });
}
