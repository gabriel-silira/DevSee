import 'package:flutter/foundation.dart';

import '../models/community_models.dart';
import '../models/demo_preferences.dart';
import '../models/technology_category.dart';
import 'demo_fixtures.dart';

import 'community_search.dart';

/// The store for one run of the demo. Creating a new instance restores the
/// fixtures. All writes are attributed to the fixed demo profile.
class DemoRepository extends ChangeNotifier {
  DemoRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final _users = {for (final user in demoUsers) user.id: user};
  final _tags = {for (final tag in demoTags) tag.id: tag};
  final _projects = {for (final project in demoProjects) project.id: project};
  final _projectSavedAt = <String, DateTime>{};
  final _devLogs = [...demoDevLogs];
  final _posts = {for (final post in demoPosts) post.id: post};
  final _likedPostIds = <String>{};
  final _savedPostIds = <String>{};
  final _followingIds = {...demoFollowingIds};
  final _followedProjectIds = <String>{};
  final _comments = {for (final comment in demoComments) comment.id: comment};
  final _notifications = {
    for (final notification in demoNotifications) notification.id: notification,
  };
  final _demoBlockedIds = <String>{};
  final _demoReports = <(String, DemoReportReason)>{};
  bool _showUnreadBadge = true;
  DemoProfileVisibility _profileVisibility = DemoProfileVisibility.everyone;
  DemoLanguage? _languagePreference;
  int _nextId = 0;

  User get currentUser => _users[demoUserId]!;
  List<User> get users => List.unmodifiable(_users.values);
  List<TechnologyTag> get tags => List.unmodifiable(_tags.values);
  Set<String> get followingIds => Set.unmodifiable(_followingIds);
  Set<String> get demoBlockedIds => Set.unmodifiable(_demoBlockedIds);
  bool get showUnreadBadge => _showUnreadBadge;
  DemoProfileVisibility get profileVisibility => _profileVisibility;
  DemoLanguage? get languagePreference => _languagePreference;
  int get demoReportCount => _demoReports.length;

  void setShowUnreadBadge(bool value) {
    if (_showUnreadBadge == value) return;
    _showUnreadBadge = value;
    notifyListeners();
  }

  void setProfileVisibility(DemoProfileVisibility value) {
    if (_profileVisibility == value) return;
    _profileVisibility = value;
    notifyListeners();
  }

  void setLanguagePreference(DemoLanguage value) {
    if (_languagePreference == value) return;
    _languagePreference = value;
    notifyListeners();
  }

  void setDemoBlocked(String userId, bool blocked) {
    _requirePeer(userId);
    _setMembership(_demoBlockedIds, userId, blocked);
  }

  bool recordDemoReport(String userId, DemoReportReason reason) {
    _requirePeer(userId);
    final recorded = _demoReports.add((userId, reason));
    if (recorded) notifyListeners();
    return recorded;
  }

  void _requirePeer(String userId) {
    if (!_users.containsKey(userId) || userId == currentUser.id) {
      throw ArgumentError.value(userId, 'userId', 'Expected another demo user');
    }
  }

  User? userById(String id) => _users[id];
  TechnologyTag? tagById(String id) => _tags[id];
  Project? projectById(String id) => _projects[id];
  Post? postById(String id) => _posts[id];

  PostImage? projectCover(Project project) =>
      project.cover ??
      posts(projectId: project.id)
          .map((post) => post.image)
          .whereType<PostImage>()
          .firstOrNull;

  bool isPostLiked(String id) => _likedPostIds.contains(id);
  bool isPostSaved(String id) => _savedPostIds.contains(id);
  bool isFollowing(String id) => _followingIds.contains(id);
  int followingCountFor(String id) => id == currentUser.id
      ? _followingIds.length
      : demoPeerFollowing[id]?.length ?? 0;

  int followerCountFor(String id) =>
      demoPeerFollowing.values.where((ids) => ids.contains(id)).length +
      (_followingIds.contains(id) ? 1 : 0);

  bool isProfileUsernameAvailable(String username) {
    final normalized = username.trim().toLowerCase();
    return !_users.values.any(
      (user) =>
          user.id != currentUser.id &&
          user.username.toLowerCase() == normalized,
    );
  }

  static bool isValidProfileUsername(String username) =>
      RegExp(r'^[a-zA-Z0-9_]{3,24}$').hasMatch(username.trim());

  static bool isValidProfileLink(String value) {
    final address = value.trim();
    if (address.isEmpty) return true;
    final uri = Uri.tryParse(address);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !RegExp(r'\s').hasMatch(address);
  }

  void updateDemoProfile({
    required String name,
    required String username,
    required String bio,
    required Iterable<String> favoriteTagIds,
    required String github,
    required String website,
  }) {
    final displayName = _requiredText(name, 'name');
    if (!isValidProfileUsername(username) ||
        !isProfileUsernameAvailable(username)) {
      throw ArgumentError.value(username, 'username', 'Invalid username');
    }
    final favorites = favoriteTagIds.toSet();
    if (!favorites.every(_tags.containsKey)) {
      throw ArgumentError.value(
        favorites,
        'favoriteTagIds',
        'Unknown technology',
      );
    }
    if (!isValidProfileLink(github) || !isValidProfileLink(website)) {
      throw ArgumentError('Invalid profile address');
    }
    _users[demoUserId] = User(
      id: demoUserId,
      name: displayName,
      username: username.trim(),
      bio: bio.trim(),
      favoriteTagIds: List.unmodifiable(favorites),
      github: github.trim(),
      website: website.trim(),
    );
    notifyListeners();
  }

  bool isFollowingProject(String id) => _followedProjectIds.contains(id);
  bool canEditProject(String id) => _projectSavedAt.containsKey(id);
  bool canAddDevLog(String id) => _projects[id]?.authorId == currentUser.id;
  int likeCountFor(String id) =>
      _requirePost(id).likeCount + (isPostLiked(id) ? 1 : 0);

  List<Post> savedPosts() =>
      List.unmodifiable(posts().where((post) => isPostSaved(post.id)));

  void setPostLiked(String id, bool liked) {
    _requirePost(id);
    _setMembership(_likedPostIds, id, liked);
  }

  void setPostSaved(String id, bool saved) {
    _requirePost(id);
    _setMembership(_savedPostIds, id, saved);
  }

  void setFollowing(String id, bool following) {
    if (!_users.containsKey(id) || id == currentUser.id) {
      throw ArgumentError.value(id, 'id', 'Invalid follow target');
    }
    _setMembership(_followingIds, id, following);
  }

  void setFollowingProject(String id, bool following) {
    if (!_projects.containsKey(id)) {
      throw ArgumentError.value(id, 'projectId', 'Unknown project');
    }
    _setMembership(_followedProjectIds, id, following);
  }

  Post _requirePost(String id) =>
      _posts[id] ?? (throw ArgumentError.value(id, 'postId', 'Unknown post'));

  void _setMembership(Set<String> ids, String id, bool included) {
    final changed = included ? ids.add(id) : ids.remove(id);
    if (changed) notifyListeners();
  }

  List<Post> posts({String? authorId, String? projectId, String? tagId}) =>
      _newestFirst(
        _posts.values.where(
          (post) =>
              (authorId == null || post.authorId == authorId) &&
              (projectId == null || post.projectId == projectId) &&
              (tagId == null || post.tagIds.contains(tagId)),
        ),
        (post) => post.createdAt,
      );

  List<Project> projects({String? authorId, String? tagId}) =>
      List.unmodifiable(
        _projects.values.where(
          (project) =>
              (authorId == null || project.authorId == authorId) &&
              (tagId == null || project.tagIds.contains(tagId)),
        ),
      );

  List<DevLogEntry> devLogFor(String projectId) => _newestFirst(
    _devLogs.where((entry) => entry.projectId == projectId),
    (entry) => entry.createdAt,
  );

  DateTime? projectUpdatedAt(String projectId) {
    final logDate = devLogFor(projectId).firstOrNull?.createdAt;
    final postDate = posts(projectId: projectId)
        .where((post) => post.kind == PostKind.projectUpdate)
        .firstOrNull
        ?.createdAt;
    DateTime? latest = _projectSavedAt[projectId];
    for (final date in [logDate, postDate]) {
      if (date != null && (latest == null || date.isAfter(latest))) {
        latest = date;
      }
    }
    return latest;
  }

  Project saveProject({
    String? projectId,
    required String title,
    required String description,
    required TechnologyCategory category,
    required Iterable<String> tagIds,
    required ProjectStatus status,
    PostImage? cover,
  }) {
    if (projectId != null && !canEditProject(projectId)) {
      throw ArgumentError.value(
        projectId,
        'projectId',
        'Project is not editable',
      );
    }
    final name = _requiredText(title, 'title');
    final body = _requiredText(description, 'description');
    final tags = tagIds.toSet();
    if (tags.isEmpty || !tags.every(_tags.containsKey)) {
      throw ArgumentError.value(tags, 'tagIds', 'Expected known technologies');
    }
    final project = Project(
      id: projectId ?? 'session-project-${++_nextId}',
      authorId: currentUser.id,
      title: name,
      summary: body,
      description: body,
      category: category,
      status: status,
      tagIds: tags,
      cover: cover,
    );
    _projects[project.id] = project;
    _projectSavedAt[project.id] = _clock().toUtc();
    notifyListeners();
    return project;
  }

  DevLogEntry addDevLog({
    required String projectId,
    required String title,
    required String body,
    required DateTime date,
    required DevLogStage stage,
  }) {
    if (!canAddDevLog(projectId)) {
      throw ArgumentError.value(projectId, 'projectId', 'Project is not owned');
    }
    final name = _requiredText(title, 'title');
    final description = _requiredText(body, 'body');
    final entry = DevLogEntry(
      id: 'session-devlog-${++_nextId}',
      projectId: projectId,
      authorId: currentUser.id,
      title: name,
      body: description,
      createdAt: date.toUtc(),
      stage: stage,
    );
    _devLogs.add(entry);
    notifyListeners();
    return entry;
  }

  List<Comment> commentsFor(String postId) => _newestFirst(
    _comments.values.where((comment) => comment.postId == postId),
    (comment) => comment.createdAt,
  );

  List<Notification> notificationsFor(String recipientId) => _newestFirst(
    _notifications.values.where(
      (notification) => notification.recipientId == recipientId,
    ),
    (notification) => notification.createdAt,
  );

  CommunitySearchResult search(
    String query, {
    CommunitySearchFilters filters = const CommunitySearchFilters(),
  }) => searchCommunity(
    query,
    filters: filters,
    posts: posts(),
    projects: _projects,
    users: _users,
    technologies: _tags,
  );

  Post publishPost({
    required String body,
    PostKind? kind,
    String? title,
    String? projectId,
    Iterable<String> tagIds = const [],
    CodeSnippet? code,
    PostImage? image,
  }) {
    final text = _requiredText(body, 'body');
    if (kind == PostKind.code && code == null) {
      throw ArgumentError('Missing code for code post');
    }
    if (kind == PostKind.projectUpdate && projectId == null) {
      throw ArgumentError('Missing project for project update');
    }
    final topic = kind == PostKind.discussion
        ? _requiredText(title ?? '', 'title')
        : title?.trim();
    if (projectId != null && !_projects.containsKey(projectId)) {
      throw ArgumentError.value(projectId, 'projectId', 'Unknown project');
    }
    final tags = tagIds.toSet();
    for (final id in tags) {
      if (!_tags.containsKey(id)) {
        throw ArgumentError.value(id, 'tagIds', 'Unknown technology tag');
      }
    }
    if (code != null) {
      _requiredText(code.filename, 'code.filename');
      _requiredText(code.language, 'code.language');
      _requiredText(code.source, 'code.source');
    }

    final post = Post(
      id: 'session-post-${++_nextId}',
      authorId: currentUser.id,
      body: text,
      kind: kind,
      title: topic,
      projectId: projectId,
      tagIds: tags,
      code: code,
      image: image,
      createdAt: _clock().toUtc(),
    );
    _posts[post.id] = post;
    notifyListeners();
    return post;
  }

  Comment addComment({required String postId, required String body}) {
    final post = _requirePost(postId);
    final text = _requiredText(body, 'body');
    final comment = Comment(
      id: 'session-comment-${++_nextId}',
      postId: postId,
      authorId: currentUser.id,
      body: text,
      createdAt: _clock().toUtc(),
    );
    _comments[comment.id] = comment;
    if (post.authorId != comment.authorId) {
      final notification = Notification(
        id: 'session-notification-${++_nextId}',
        recipientId: post.authorId,
        actorId: comment.authorId,
        kind: NotificationKind.comment,
        targetId: postId,
        createdAt: comment.createdAt,
      );
      _notifications[notification.id] = notification;
    }
    notifyListeners();
    return comment;
  }

  void markNotificationRead(String id) {
    final notification = _notifications[id];
    if (notification == null || notification.recipientId != currentUser.id) {
      throw ArgumentError.value(id, 'id', 'Unknown notification for demo user');
    }
    if (notification.isRead) return;
    _notifications[id] = notification.asRead();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    final unread = notificationsFor(currentUser.id)
        .where((item) => !item.isRead);
    if (unread.isEmpty) return;
    for (final notification in unread) {
      _notifications[notification.id] = notification.asRead();
    }
    notifyListeners();
  }
}

String _requiredText(String value, String field) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) throw ArgumentError('Missing text for $field');
  return trimmed;
}

List<T> _newestFirst<T>(Iterable<T> items, DateTime Function(T) dateOf) {
  final sorted = items.indexed.toList()
    ..sort((a, b) {
      final byDate = dateOf(b.$2).compareTo(dateOf(a.$2));
      return byDate == 0 ? b.$1.compareTo(a.$1) : byDate;
    });
  return List.unmodifiable(sorted.map((item) => item.$2));
}
