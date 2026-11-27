import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/features/explore/explore_page.dart';
import 'package:devsee_app/features/home/feed_post_details.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppLocalizations> _open(
  WidgetTester tester, {
  required Size size,
  required Locale locale,
  double scale = 1,
}) async {
  final platform = tester.binding.platformDispatcher;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  platform.defaultRouteNameTestValue = '/explore';
  platform.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(platform.clearDefaultRouteNameTestValue);
  addTearDown(platform.clearTextScaleFactorTestValue);
  await tester.pumpWidget(DevSeeApp(locale: locale));
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(ExplorePage)));
}

Finder _category(String label) => find.widgetWithText(OutlinedButton, label);

void main() {
  testWidgets('Portuguese mobile shows all sections and browses categories', (
    tester,
  ) async {
    final strings = await _open(
      tester,
      size: const Size(320, 568),
      locale: const Locale('pt', 'BR'),
      scale: 2,
    );
    for (final section in [
      strings.exploreTrending,
      strings.exploreDevelopers,
      strings.exploreTechnologies,
      strings.exploreRecommended,
      strings.exploreCategories,
    ]) {
      expect(find.text(section), findsOneWidget);
    }
    for (final label in [
      strings.exploreWeb,
      strings.exploreMobile,
      strings.exploreAi,
      strings.exploreIoT,
      strings.exploreRobotics,
      strings.exploreGames,
      strings.exploreOpenSource,
      strings.exploreDesign,
    ]) {
      expect(_category(label), findsOneWidget);
    }
    expect(
      tester.getTopLeft(find.text('MyGarden')).dy,
      greaterThan(tester.getTopLeft(find.text('Tiny Rover')).dy),
    );
    final web = _category(strings.exploreWeb);
    await tester.ensureVisible(web);
    await tester.tap(web);
    await tester.pumpAndSettle();
    final results = find.text(
      strings.exploreCategoryResults(strings.exploreWeb),
    );
    expect(results.hitTestable(), findsOneWidget);
    final post = find.byKey(const ValueKey('react-map-idea')).last;
    await tester.ensureVisible(post);
    final scroll = find.descendant(
      of: find.byType(ExplorePage),
      matching: find.byType(Scrollable),
    );
    final offset = tester.state<ScrollableState>(scroll).position.pixels;
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(find.byType(FeedPostDetails), findsOneWidget);
    expect(
      find.textContaining('Would you keep the selected pin'),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(results, findsOneWidget);
    expect(tester.state<ScrollableState>(scroll).position.pixels, offset);
    final games = _category(strings.exploreGames);
    await tester.ensureVisible(games);
    await tester.tap(games);
    await tester.pumpAndSettle();
    final empty = find.text(strings.exploreCategoryEmpty);
    expect(empty, findsOneWidget);
    expect(tester.getRect(scroll).overlaps(tester.getRect(empty)), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop lays out projects side by side and shares changes', (
    tester,
  ) async {
    final strings = await _open(
      tester,
      size: const Size(1440, 900),
      locale: const Locale('en'),
    );
    final tiny = tester.getTopLeft(find.text('Tiny Rover'));
    final soil = tester.getTopLeft(find.text('MyGarden'));
    expect(tiny.dy, soil.dy);
    expect(tiny.dx, lessThan(soil.dx));
    final explore = find.byType(ExplorePage);
    expect(tester.getSize(explore).width, greaterThan(720));
    final repository = DemoSessionScope.read(tester.element(explore));
    final follow = find.byTooltip(strings.feedFollow('Theo Park'));
    await tester.ensureVisible(follow);
    await tester.tap(follow);
    await tester.pumpAndSettle();
    expect(repository.isFollowing('theo'), isTrue);
    expect(find.byTooltip(strings.feedUnfollow('Theo Park')), findsOneWidget);

    repository.publishPost(body: 'Explore session post', tagIds: ['flutter']);
    await tester.pumpAndSettle();
    final post = find.text('Explore session post');
    await tester.ensureVisible(post);
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(find.byType(FeedPostDetails), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(explore.hitTestable(), findsOneWidget);
    expect(post.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
