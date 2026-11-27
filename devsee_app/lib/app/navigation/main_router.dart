import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/models/community_models.dart'
    show NotificationKind, NotificationTarget;
import '../../features/create_post/create_post_page.dart';
import '../../features/demo_entry/demo_entry_screen.dart';
import '../../features/explore/explore_page.dart';
import '../../features/explore/explore_search_page.dart';
import '../../features/home/feed_post_details.dart';
import '../../features/home/home_feed.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/profile/profile_editor_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/projects/project_details_page.dart';
import '../../features/projects/project_editor_page.dart';
import '../../features/projects/projects_page.dart';
import '../../features/settings/settings_page.dart';
import 'main_destination.dart';
import 'main_shell.dart';

const _splashPath = '/';
const _onboardingPath = '/onboarding';
const _loginPath = '/login';
const _registerPath = '/register';
const _recoveryPath = '/forgot-password';
const _postPrefix = '/posts/';
const _explorePostPrefix = '/explore/posts/';
const _searchPath = '/explore/search';
const _searchPostPrefix = '$_searchPath/posts/';
const _commentsSuffix = '/comments';
const _projectPrefix = '/projects/';
const _homeProjectPrefix = '/home/projects/';
const _exploreProjectPrefix = '/explore/projects/';
const _searchProjectPrefix = '$_searchPath/projects/';
const _newProjectSegment = 'new';
const _editProjectSuffix = '/edit';
const _addDevLogSuffix = '/devlogs/new';
const _profilePath = '/profile';
const _homePeople = '/home/people/';
const _explorePeople = '/explore/people/';
const _searchPeople = '$_searchPath/people/';
const _notificationsPath = '/notifications';
const _notificationPosts = '$_notificationsPath/posts/';
const _notificationProjects = '$_notificationsPath/projects/';
const _notificationPeople = '$_notificationsPath/people/';
const _entryViews = {
  _loginPath: DemoEntryView.login,
  _registerPath: DemoEntryView.register,
  _recoveryPath: DemoEntryView.recovery,
};

String? _postId(String path) {
  final prefix = _postPrefixFor(path);
  if (prefix == null) return null;
  final id = path.substring(
    prefix.length,
    _hasCommentsPath(path, prefix)
        ? path.length - _commentsSuffix.length
        : path.length,
  );
  return id.isEmpty || id.contains('/') ? null : id;
}

String? _postPrefixFor(String path) {
  for (final prefix in [
    _postPrefix,
    _explorePostPrefix,
    _searchPostPrefix,
    _notificationPosts,
  ]) {
    if (path.startsWith(prefix)) return prefix;
  }
  return null;
}

bool _hasCommentsPath(String path, String prefix) =>
    path.length > prefix.length + _commentsSuffix.length &&
    path.endsWith(_commentsSuffix);

String? _projectSegment(String path) {
  for (final prefix in [
    _projectPrefix,
    _homeProjectPrefix,
    _exploreProjectPrefix,
    _searchProjectPrefix,
    _notificationProjects,
  ]) {
    if (!path.startsWith(prefix)) continue;
    final segment = path.substring(prefix.length);
    return segment.isEmpty || segment.contains('/') ? null : segment;
  }
  return null;
}

String? _projectEditorParent(String path) {
  for (final suffix in [_editProjectSuffix, _addDevLogSuffix]) {
    if (!path.endsWith(suffix)) continue;
    final parent = path.substring(0, path.length - suffix.length);
    final segment = _projectSegment(parent);
    if (segment != null && parent != '$_projectPrefix$_newProjectSegment') {
      return parent;
    }
  }
  return null;
}

String _projectOrigin(String path) {
  if (path.startsWith(_homeProjectPrefix)) return MainDestination.home.path;
  if (path.startsWith(_exploreProjectPrefix)) {
    return MainDestination.explore.path;
  }
  if (path.startsWith(_searchProjectPrefix)) return _searchPath;
  if (path.startsWith(_notificationProjects)) return _notificationsPath;
  return MainDestination.projects.path;
}

typedef _ProfileRoute = ({
  String path,
  String? userId,
  String? child,
  String origin,
});

bool _isProfileChild(String path) =>
    path == '/edit' ||
    (path.startsWith(_postPrefix) && _postId(path) != null) ||
    (path.startsWith(_projectPrefix) &&
        path != '$_projectPrefix$_newProjectSegment' &&
        (_projectSegment(path) != null || _projectEditorParent(path) != null));

_ProfileRoute? _profileRoute(String path) {
  if (path == _profilePath) {
    return (path: path, userId: null, child: null, origin: _profilePath);
  }
  if (path.startsWith('$_profilePath/')) {
    final child = path.substring(_profilePath.length);
    if (_isProfileChild(child)) {
      return (
        path: _profilePath,
        userId: null,
        child: child,
        origin: _profilePath,
      );
    }
    if (child.startsWith('/posts/') || child.startsWith('/projects/')) {
      return null;
    }
  }
  for (final (prefix, origin) in [
    ('$_profilePath/', _profilePath),
    (_homePeople, MainDestination.home.path),
    (_explorePeople, MainDestination.explore.path),
    (_searchPeople, _searchPath),
    (_notificationPeople, _notificationsPath),
  ]) {
    if (!path.startsWith(prefix)) continue;
    final tail = path.substring(prefix.length);
    final childStart = tail.indexOf('/');
    final id = childStart < 0 ? tail : tail.substring(0, childStart);
    final child = childStart < 0 ? null : tail.substring(childStart);
    if (id.isEmpty || (child != null && !_isProfileChild(child))) return null;
    return (path: '$prefix$id', userId: id, child: child, origin: origin);
  }
  return null;
}

String _settingsFrom(String origin) =>
    origin == _profilePath ? '/settings' : '$origin/settings';

({String path, String origin, bool editing})? _settingsRoute(String path) {
  final editing = path.endsWith('/edit');
  final base = editing ? path.substring(0, path.length - '/edit'.length) : path;
  for (final destination in MainDestination.values) {
    if (base == _settingsFrom(destination.path)) {
      return (path: base, origin: destination.path, editing: editing);
    }
  }
  return null;
}

class MainRouter extends RouterDelegate<String> with ChangeNotifier {
  final _routeObserver = _MainRouteObserver();
  final _routeInformationProvider = PlatformRouteInformationProvider(
    initialRouteInformation: RouteInformation(
      uri: Uri.parse(
        WidgetsBinding.instance.platformDispatcher.defaultRouteName,
      ),
    ),
  );

  late final config = RouterConfig<String>(
    routeInformationProvider: _routeInformationProvider,
    routeInformationParser: const _MainRouteParser(),
    routerDelegate: this,
    backButtonDispatcher: RootBackButtonDispatcher(),
  );

  String _path = _splashPath;
  String _createOrigin = MainDestination.home.path;
  String? _publishedPostId;
  String? _createdProjectId;

  String get _backPath {
    if (_path == MainDestination.create.path) return _createOrigin;
    if (_settingsRoute(_path) case final settings?) {
      return settings.editing ? settings.path : settings.origin;
    }
    if (_profileRoute(_path) case final profile?) {
      if (profile.child case final child?) {
        final parent = _projectEditorParent(child);
        return parent == null ? profile.path : '${profile.path}$parent';
      }
      if (profile.path != _profilePath) return profile.origin;
    }
    if (_projectEditorParent(_path) case final parent?) return parent;
    if (_projectSegment(_path) != null) return _projectOrigin(_path);
    if (_path.startsWith(_notificationPosts)) return _notificationsPath;
    if (_entryViews.containsKey(_path)) return _loginPath;
    if (_path.startsWith(_searchPostPrefix)) return _searchPath;
    if (_path == _searchPath || _path.startsWith(_explorePostPrefix)) {
      return MainDestination.explore.path;
    }
    return MainDestination.home.path;
  }

  @override
  String get currentConfiguration => _path;

  @override
  Future<void> setNewRoutePath(String configuration) {
    _setPath(configuration);
    return SynchronousFuture<void>(null);
  }

  @override
  Future<bool> popRoute() {
    if ((_path == '$_projectPrefix$_newProjectSegment' ||
            _projectEditorParent(_path) != null ||
            _profileRoute(_path) != null ||
            _settingsRoute(_path) != null) &&
        _routeObserver.hasOverlay) {
      return _routeObserver.navigator!.maybePop();
    }
    if (_path == _splashPath ||
        _path == _onboardingPath ||
        _path == _loginPath ||
        _path == MainDestination.home.path) {
      return SynchronousFuture(false);
    }
    _goTo(_backPath);
    return SynchronousFuture(true);
  }

  void _goTo(String path) {
    if (_path == path) return;
    _setPath(path);
    notifyListeners();
  }

  void _setPath(String path) {
    if (path == MainDestination.create.path &&
        _path != path &&
        _settingsRoute(_path)?.origin != path) {
      final wasOnTab = MainDestination.values.any((tab) => tab.path == _path);
      _createOrigin = wasOnTab ? _path : MainDestination.home.path;
    }
    _path = path;
  }

  @override
  void dispose() {
    _routeInformationProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settingsRoute(_path);
    final profile = _profileRoute(_path);
    final leaf = profile?.child ?? _path;
    final postId = _postId(leaf);
    final projectEditorParent = _projectEditorParent(leaf);
    final projectLeaf = projectEditorParent ?? leaf;
    final projectSegment = _projectSegment(projectLeaf);
    final projectPath = profile == null
        ? projectLeaf
        : '${profile.path}$projectLeaf';
    final contextualProfile = profile != null && profile.userId != null;
    final showingNotifications =
        _path == _notificationsPath ||
        profile?.origin == _notificationsPath ||
        _path.startsWith(_notificationPosts) ||
        _path.startsWith(_notificationProjects);
    final showingSearch =
        profile?.origin == _searchPath ||
        _path == _searchPath ||
        _path.startsWith(_searchPostPrefix) ||
        _path.startsWith(_searchProjectPrefix);
    final backPath = _backPath;
    final shellPath =
        settings?.origin ??
        (showingNotifications
            ? MainDestination.home.path
            : switch ((showingSearch, profile, projectSegment, postId)) {
                (true, _, _, _) => MainDestination.explore.path,
                (_, final active?, _, _) => active.origin,
                (_, _, String(), _) => _projectOrigin(projectLeaf),
                (_, _, _, String()) => backPath,
                _ => _path,
              });
    void closeCurrentPage() {
      Router.neglect(context, () => _goTo(backPath));
    }

    void navigate(String path) => Router.navigate(context, () => _goTo(path));
    ProfilePage profilePage(String path, {String? id, VoidCallback? onBack}) =>
        ProfilePage(
          userId: id,
          onBack: onBack,
          onSettings: id == null
              ? () => navigate(_settingsFrom(_profilePath))
              : null,
          onEdit: () => navigate('$path/edit'),
          onPost: (postId) => navigate('$path$_postPrefix$postId'),
          onComments: (postId) =>
              navigate('$path$_postPrefix$postId$_commentsSuffix'),
          onProject: (projectId) => navigate('$path$_projectPrefix$projectId'),
        );

    return Navigator(
      observers: [_routeObserver],
      pages: [
        if (_path == _splashPath)
          _NoTransitionPage(
            key: const ValueKey(_splashPath),
            child: SplashScreen(
              onFinished: () {
                if (_path == _splashPath) {
                  Router.neglect(context, () => _goTo(_onboardingPath));
                }
              },
            ),
          )
        else if (_path == _onboardingPath)
          _NoTransitionPage(
            key: const ValueKey(_onboardingPath),
            child: OnboardingScreen(
              onFinished: () {
                Router.neglect(context, () => _goTo(_loginPath));
              },
            ),
          )
        else if (_entryViews[_path] case final view?)
          _NoTransitionPage(
            key: ValueKey(_path),
            child: DemoEntryScreen(
              view: view,
              onDemo: () {
                Router.neglect(context, () => _goTo(MainDestination.home.path));
              },
              onRegister: () =>
                  Router.navigate(context, () => _goTo(_registerPath)),
              onRecovery: () =>
                  Router.navigate(context, () => _goTo(_recoveryPath)),
              onBack: () => Router.neglect(context, () => _goTo(_loginPath)),
            ),
          )
        else
          MaterialPage<void>(
            key: const ValueKey('main-shell'),
            child: MainShell(
              destination: MainDestination.values.firstWhere(
                (destination) => destination.path == shellPath,
              ),
              home: HomeFeed(
                key: PageStorageKey(_publishedPostId ?? 'home-feed'),
                onPostSelected: (id) =>
                    Router.navigate(context, () => _goTo('$_postPrefix$id')),
                onCommentsSelected: (id) => Router.navigate(
                  context,
                  () => _goTo('$_postPrefix$id$_commentsSuffix'),
                ),
                onProjectSelected: (id) => Router.navigate(
                  context,
                  () => _goTo('$_homeProjectPrefix$id'),
                ),
                onAuthorSelected: (id) => navigate('$_homePeople$id'),
                onNotifications: () => navigate(_notificationsPath),
              ),
              explore: ExplorePage(
                onDeveloperSelected: (id) => navigate('$_explorePeople$id'),
                onProjectSelected: (id) => Router.navigate(
                  context,
                  () => _goTo('$_exploreProjectPrefix$id'),
                ),
                onSearch: () =>
                    Router.navigate(context, () => _goTo(_searchPath)),
                onPostSelected: (id) => Router.navigate(
                  context,
                  () => _goTo('$_explorePostPrefix$id'),
                ),
              ),
              create: CreatePostPage(
                onCancel: closeCurrentPage,
                onPublished: (id) {
                  _publishedPostId = id;
                  Router.neglect(
                    context,
                    () => _goTo(MainDestination.home.path),
                  );
                },
              ),
              projects: ProjectsPage(
                createdProjectId: _createdProjectId,
                onProjectSelected: (id) =>
                    Router.navigate(context, () => _goTo('$_projectPrefix$id')),
                onCreate: () => Router.navigate(
                  context,
                  () => _goTo('$_projectPrefix$_newProjectSegment'),
                ),
              ),
              profile: profilePage(_profilePath),
              onSettings: () => navigate(_settingsFrom(shellPath)),
              onDestinationSelected: (destination) {
                if (destination.path == _path) return;
                Router.navigate(context, () => _goTo(destination.path));
              },
            ),
          ),
        if (showingNotifications)
          MaterialPage<void>(
            key: const ValueKey(_notificationsPath),
            name: _notificationsPath,
            child: NotificationsPage(
              onBack: () => Router.neglect(
                context,
                () => _goTo(MainDestination.home.path),
              ),
              onOpen: (notification) {
                final id = notification.targetId;
                final destination = switch (notification.kind.target) {
                  NotificationTarget.profile => '$_notificationPeople$id',
                  NotificationTarget.project => '$_notificationProjects$id',
                  NotificationTarget.post =>
                    '$_notificationPosts$id'
                        '${notification.kind == NotificationKind.comment || notification.kind == NotificationKind.mention ? _commentsSuffix : ''}',
                };
                navigate(destination);
              },
            ),
          ),
        if (settings != null)
          MaterialPage<void>(
            key: ValueKey(settings.path),
            name: settings.path,
            child: SettingsPage(
              onBack: () =>
                  Router.neglect(context, () => _goTo(settings.origin)),
              onEditProfile: () => navigate('${settings.path}/edit'),
            ),
          ),
        if (settings?.editing == true)
          MaterialPage<void>(
            key: ValueKey(_path),
            name: _path,
            child: ProfileEditorPage(onClose: closeCurrentPage),
          ),
        if (showingSearch)
          MaterialPage<void>(
            key: const ValueKey(_searchPath),
            name: _searchPath,
            child: ExploreSearchPage(
              onDeveloperSelected: (id) => navigate('$_searchPeople$id'),
              onProjectSelected: (id) => Router.navigate(
                context,
                () => _goTo('$_searchProjectPrefix$id'),
              ),
              onBack: () => Router.neglect(
                context,
                () => _goTo(MainDestination.explore.path),
              ),
              onPostSelected: (id) => Router.navigate(
                context,
                () => _goTo('$_searchPostPrefix$id'),
              ),
            ),
          ),
        if (contextualProfile)
          MaterialPage<void>(
            key: ValueKey(profile.path),
            name: profile.path,
            child: profilePage(
              profile.path,
              id: profile.userId,
              onBack: () =>
                  Router.neglect(context, () => _goTo(profile.origin)),
            ),
          ),
        if (profile?.child == '/edit')
          MaterialPage<void>(
            key: ValueKey(_path),
            name: _path,
            child: ProfileEditorPage(
              userId: profile?.userId,
              onClose: closeCurrentPage,
            ),
          ),
        if (postId != null)
          MaterialPage<void>(
            key: ValueKey(_path),
            name: _path,
            child: FeedPostDetails(
              postId: postId,
              onBack: closeCurrentPage,
              showComments: _hasCommentsPath(leaf, _postPrefixFor(leaf)!),
            ),
          ),
        if (projectSegment != null)
          MaterialPage<void>(
            key: ValueKey(projectPath),
            name: projectPath,
            child: projectPath == '$_projectPrefix$_newProjectSegment'
                ? ProjectEditorPage(
                    onCancel: closeCurrentPage,
                    onSaved: (id) {
                      _createdProjectId = id;
                      closeCurrentPage();
                    },
                  )
                : ProjectDetailsPage(
                    projectId: projectSegment,
                    onBack: () => Router.neglect(
                      context,
                      () => _goTo(profile?.path ?? _projectOrigin(projectLeaf)),
                    ),
                    onEdit: () => Router.navigate(
                      context,
                      () => _goTo('$projectPath$_editProjectSuffix'),
                    ),
                    onAddDevLog: () => Router.navigate(
                      context,
                      () => _goTo('$projectPath$_addDevLogSuffix'),
                    ),
                  ),
          ),
        if (projectEditorParent != null && projectSegment != null)
          MaterialPage<void>(
            key: ValueKey(_path),
            name: _path,
            child: _path.endsWith(_editProjectSuffix)
                ? ProjectEditorPage(
                    projectId: projectSegment,
                    onCancel: closeCurrentPage,
                    onSaved: (_) => closeCurrentPage(),
                  )
                : DevLogEditorPage(
                    projectId: projectSegment,
                    onCancel: closeCurrentPage,
                    onSaved: closeCurrentPage,
                  ),
          ),
      ],
      onDidRemovePage: (page) {
        if (page.name == _path &&
            (_path == _searchPath ||
                _postId(_path) != null ||
                _projectSegment(_path) != null ||
                _projectEditorParent(_path) != null ||
                settings != null ||
                showingNotifications ||
                (profile != null && _path != _profilePath))) {
          closeCurrentPage();
        }
      },
    );
  }
}

class _MainRouteObserver extends NavigatorObserver {
  Route<dynamic>? _top;

  bool get hasOverlay => _top != null && _top!.settings is! Page;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _top = topRoute;
  }
}

class _NoTransitionPage extends Page<void> {
  const _NoTransitionPage({super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => PageRouteBuilder<void>(
    settings: this,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (_, _, _) => child,
  );
}

class _MainRouteParser extends RouteInformationParser<String> {
  const _MainRouteParser();

  @override
  Future<String> parseRouteInformation(RouteInformation information) {
    final path = information.uri.path;
    final knownPath =
        path == _onboardingPath ||
        path == _searchPath ||
        path == _notificationsPath ||
        _settingsRoute(path) != null ||
        _profileRoute(path) != null ||
        _projectEditorParent(path) != null ||
        _projectSegment(path) != null ||
        _postId(path) != null ||
        _entryViews.containsKey(path) ||
        MainDestination.values.any((destination) => destination.path == path);
    return SynchronousFuture(knownPath ? path : _splashPath);
  }

  @override
  RouteInformation restoreRouteInformation(String configuration) {
    return RouteInformation(uri: Uri(path: configuration));
  }
}
