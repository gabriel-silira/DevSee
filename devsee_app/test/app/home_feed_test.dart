import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/features/home/feed_post_details.dart';
import 'package:devsee_app/features/home/home_feed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(
  WidgetTester tester,
  Size size, {
  Locale locale = const Locale('en'),
  double scale = 1,
  String path = '/home',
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
}

Finder _feedScroll(String tab) => find
    .descendant(
      of: find.byKey(PageStorageKey('$tab-feed')),
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  testWidgets('mobile feed scrolls, filters by tab and returns to its place', (
    tester,
  ) async {
    await _open(
      tester,
      const Size(320, 568),
      locale: const Locale('pt', 'BR'),
      scale: 2,
    );
    expect(find.text('Para você'), findsOneWidget);
    expect(find.text('Seguindo'), findsOneWidget);
    expect(find.byTooltip('Pesquisar'), findsOneWidget);
    expect(find.byTooltip('Notificações'), findsOneWidget);
    expect(find.text('Rafa Nunes'), findsOneWidget);
    final rover = find.byKey(const ValueKey('rover-repair'));
    expect(
      find.descendant(of: rover, matching: find.byType(Image)),
      findsOneWidget,
    );
    final map = find.byKey(const ValueKey('react-map-idea'));
    final mapAuthor = find.descendant(
      of: map,
      matching: find.text('Theo Park'),
    );
    final forYou = _feedScroll('for-you');
    await tester.scrollUntilVisible(mapAuthor, 220, scrollable: forYou);
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(forYou).position.pixels;
    expect(offset, greaterThan(0));
    await tester.tap(mapAuthor.hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(FeedPostDetails), findsOneWidget);
    expect(find.text('Publicação'), findsOneWidget);
    final detailScroll = find.descendant(
      of: find.byType(FeedPostDetails),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Comentários'),
      220,
      scrollable: detailScroll.first,
    );
    expect(find.text('Comentários'), findsOneWidget);
    expect(find.textContaining('announce the filter result'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(forYou).position.pixels, offset);

    await tester.tap(find.text('Seguindo'));
    await tester.pumpAndSettle();
    final following = _feedScroll('following');
    expect(following.hitTestable(), findsOneWidget);
    expect(find.text('Rafa Nunes').hitTestable(), findsOneWidget);
    expect(map.hitTestable(), findsNothing);
    await tester.tap(find.text('Para você'));
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(forYou).position.pixels, offset);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop feed reads session updates within reading width', (
    tester,
  ) async {
    await _open(tester, const Size(1440, 900));
    final home = find.byType(HomeFeed);
    expect(tester.getSize(home).width, lessThanOrEqualTo(720));
    expect(find.text('For You'), findsOneWidget);
    expect(find.byTooltip('Notifications'), findsOneWidget);
    expect(find.text('@rafanunes'), findsOneWidget);
    expect(find.text('32'), findsOneWidget);
    final repository = DemoSessionScope.read(tester.element(home));
    repository.publishPost(body: 'Live feed example');
    await tester.pumpAndSettle();
    expect(find.text('Live feed example').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Live feed example'));
    await tester.pumpAndSettle();
    expect(find.text('No comments yet'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Live feed example').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unknown post link has a localized route back', (tester) async {
    await _open(
      tester,
      const Size(800, 600),
      locale: const Locale('pt', 'BR'),
      path: '/posts/unavailable',
    );
    expect(find.text('Esta publicação está indisponível.'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Para você'), findsOneWidget);
  });

  testWidgets('likes, saves, follows and comments stay synchronized', (
    tester,
  ) async {
    await _open(tester, const Size(1440, 900));
    final home = find.byType(HomeFeed);
    final repository = DemoSessionScope.read(tester.element(home));
    final rover = find.byKey(const ValueKey('rover-repair'));
    Finder action(String tooltip) =>
        find.descendant(of: rover, matching: find.byTooltip(tooltip));

    await tester.tap(action('Like'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: rover, matching: find.text('33')),
      findsOneWidget,
    );
    await tester.tap(action('Save'));
    await tester.pumpAndSettle();
    expect(repository.savedPosts().single.id, 'rover-repair');
    await tester.tap(action('Unfollow Rafa Nunes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(rover.hitTestable(), findsNothing);
    await tester.tap(find.text('For You'));
    await tester.pumpAndSettle();
    await tester.tap(action('Follow Rafa Nunes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(rover.hitTestable(), findsOneWidget);

    await tester.tap(action('Open comments'));
    await tester.pumpAndSettle();
    expect(find.byType(FeedPostDetails), findsOneWidget);
    expect(find.text('Comments').hitTestable(), findsOneWidget);
    final send = find.widgetWithText(FilledButton, 'Post comment');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('Enter a comment to continue.'), findsOneWidget);
    expect(repository.commentsFor('rover-repair'), isEmpty);
    await tester.enterText(find.byType(TextField), '  Nice wiring labels.  ');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('Nice wiring labels.'), findsOneWidget);
    expect(
      repository.commentsFor('rover-repair').single.authorId,
      repository.currentUser.id,
    );
    expect(repository.isPostLiked('rover-repair'), isTrue);
    expect(repository.isPostSaved('rover-repair'), isTrue);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: rover, matching: find.text('1')),
      findsOneWidget,
    );
    await tester.tap(action('Remove like'));
    await tester.pumpAndSettle();
    await tester.tap(action('Remove from saved'));
    await tester.pumpAndSettle();
    expect(repository.likeCountFor('rover-repair'), 32);
    expect(repository.savedPosts(), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
