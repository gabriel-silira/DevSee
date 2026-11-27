import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/app/navigation/main_shell.dart';
import 'package:devsee_app/data/local/demo_repository.dart';
import 'package:devsee_app/data/models/community_models.dart';
import 'package:devsee_app/features/create_post/create_post_page.dart';
import 'package:devsee_app/features/explore/explore_page.dart';
import 'package:devsee_app/features/home/code_post_view.dart';
import 'package:devsee_app/features/home/home_feed.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppLocalizations> _open(
  WidgetTester tester,
  Size size,
  Locale locale, {
  String path = '/create',
  double scale = 1,
}) async {
  final platform = tester.binding.platformDispatcher;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  platform.defaultRouteNameTestValue = path;
  platform.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(platform.clearDefaultRouteNameTestValue);
  addTearDown(platform.clearTextScaleFactorTestValue);
  await tester.pumpWidget(DevSeeApp(locale: locale));
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(MainShell)));
}

Finder _field(String key) => find.descendant(
  of: find.byKey(ValueKey('compose-$key')),
  matching: find.byType(TextField),
);

DemoRepository _repository(WidgetTester tester) =>
    DemoSessionScope.read(tester.element(find.byType(CreatePostPage)));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final field = _field(key);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _select(WidgetTester tester, String label) async {
  await _tap(
    tester,
    find.byWidgetPredicate((widget) => widget is DropdownButtonFormField),
  );
  await _tap(tester, find.text(label).hitTestable().last);
}

Finder _publishButton(AppLocalizations strings) =>
    find.widgetWithText(FilledButton, strings.composePublish);

Future<Post> _publish(
  WidgetTester tester,
  AppLocalizations strings,
  DemoRepository repository,
) async {
  final previousCount = repository.posts().length;
  await _tap(tester, _publishButton(strings));
  expect(find.byType(HomeFeed), findsOneWidget);
  expect(find.text(strings.composePublished), findsOneWidget);
  expect(repository.posts(), hasLength(previousCount + 1));
  final post = repository.posts().first;
  expect(find.byKey(ValueKey(post.id)), findsOneWidget);
  expect(repository.search(post.body).posts.first, same(post));
  expect(tester.takeException(), isNull);
  return post;
}

void main() {
  testWidgets(
    'Moment validates content and publishes a local image with tags',
    (tester) async {
      final strings = await _open(
        tester,
        const Size(320, 568),
        const Locale('pt', 'BR'),
        path: '/home',
        scale: 2,
      );
      await _tap(tester, find.text(strings.feedFollowing));
      await _tap(tester, find.widgetWithText(TextButton, strings.navCreate));
      final repository = _repository(tester);
      await _tap(tester, _publishButton(strings));
      expect(repository.posts(), hasLength(12));
      expect(find.text(strings.composeRequired), findsOneWidget);
      const body = 'Teste de bancada da sessão.';
      await _type(tester, 'body', body);
      await _select(tester, strings.composeRover);
      await _tap(tester, find.widgetWithText(FilterChip, 'Arduino'));
      final preview = find.byKey(const ValueKey('compose-preview-card'));
      expect(
        find.descendant(of: preview, matching: find.text(body)),
        findsOneWidget,
      );
      final post = await _publish(tester, strings, repository);
      expect(post.kind, PostKind.moment);
      expect(post.image, PostImage.rover);
      expect(post.tagIds, ['arduino']);
      expect(post.body, body);
    },
  );

  testWidgets(
    'Code validates language and preserves code in preview and feed',
    (tester) async {
      final strings = await _open(
        tester,
        const Size(1440, 900),
        const Locale('en'),
      );
      final repository = _repository(tester);
      await _tap(tester, find.widgetWithText(ChoiceChip, strings.composeCode));
      await _type(tester, 'body', 'Local code example.');
      await _type(tester, 'filename', 'sample.py');
      const source = 'def sample():\n    return 42\n';
      await _type(tester, 'source', source);
      await _tap(tester, _publishButton(strings));
      expect(repository.posts(), hasLength(12));
      expect(find.text(strings.composeSelectLanguage), findsOneWidget);
      await _select(tester, 'Python');
      expect(find.byType(CodePostView), findsOneWidget);
      final post = await _publish(tester, strings, repository);
      expect(post.kind, PostKind.code);
      expect(post.code, (
        filename: 'sample.py',
        language: 'python',
        source: source,
      ));
      expect(find.text('sample.py'), findsOneWidget);
    },
  );

  testWidgets('Project Update requires and keeps a project association', (
    tester,
  ) async {
    final strings = await _open(
      tester,
      const Size(1440, 900),
      const Locale('en'),
    );
    final repository = _repository(tester);
    await _tap(
      tester,
      find.widgetWithText(ChoiceChip, strings.composeProjectUpdate),
    );
    await _type(tester, 'body', 'The prototype completed another dry run.');
    await _tap(tester, _publishButton(strings));
    expect(repository.posts(), hasLength(12));
    expect(find.text(strings.composeSelectProject), findsOneWidget);
    await _select(tester, 'MyGarden');
    final post = await _publish(tester, strings, repository);
    expect(post.kind, PostKind.projectUpdate);
    expect(post.projectId, 'soil-signal');
    expect(repository.posts(projectId: 'soil-signal').first, same(post));
  });

  testWidgets('Discussion requires a topic and publishes it with the body', (
    tester,
  ) async {
    final strings = await _open(
      tester,
      const Size(390, 844),
      const Locale('pt', 'BR'),
    );
    final repository = _repository(tester);
    await _tap(
      tester,
      find.widgetWithText(ChoiceChip, strings.composeDiscussion),
    );
    await _type(
      tester,
      'body',
      'Quero comparar duas formas de organizar a bancada.',
    );
    await _tap(tester, _publishButton(strings));
    expect(repository.posts(), hasLength(12));
    expect(find.text(strings.composeRequired), findsOneWidget);
    await _type(tester, 'topic', 'Organização das ferramentas');
    final post = await _publish(tester, strings, repository);
    expect(post.kind, PostKind.discussion);
    expect(post.title, 'Organização das ferramentas');
    expect(find.text(post.title!), findsOneWidget);
    expect(
      repository.search('organizacao ferramentas').posts.single,
      same(post),
    );
  });

  testWidgets('cancel restores Explore and discards the draft', (tester) async {
    final strings = await _open(
      tester,
      const Size(390, 844),
      const Locale('en'),
      path: '/explore',
    );
    final create = find.widgetWithText(TextButton, strings.navCreate);
    await _tap(tester, create);
    final repository = _repository(tester);
    await _type(tester, 'body', 'Discard this draft.');
    final cancel = MaterialLocalizations.of(
      tester.element(find.byType(CreatePostPage)),
    ).cancelButtonLabel;
    await _tap(tester, find.widgetWithText(OutlinedButton, cancel));
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(repository.posts(), hasLength(12));
    await _tap(tester, create);
    expect(tester.widget<TextField>(_field('body')).controller?.text, '');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
  });
}
