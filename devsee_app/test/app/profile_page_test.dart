import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/data/models/community_models.dart';
import 'package:devsee_app/data/models/technology_category.dart';
import 'package:devsee_app/features/home/feed_post_details.dart';
import 'package:devsee_app/features/profile/profile_page.dart';
import 'package:devsee_app/features/projects/project_details_page.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(
  WidgetTester tester,
  String path,
  Size size,
  Locale locale, {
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
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _write(WidgetTester tester, int index, String value) async {
  final field = find.byType(TextFormField).at(index);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Finder _tab(String label, {bool skipOffstage = true}) => find.byWidgetPredicate(
  (widget) => widget is Tab && widget.text == label,
  description: 'tab $label',
  skipOffstage: skipOffstage,
);

Future<void> _scrollProfileToTop(WidgetTester tester) async {
  final scrollable = find
      .descendant(
        of: find.byType(ProfilePage),
        matching: find.byType(Scrollable),
      )
      .first;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('edits the demo profile at 200% text in Portuguese', (
    tester,
  ) async {
    await _open(
      tester,
      '/profile',
      const Size(320, 568),
      const Locale('pt', 'BR'),
      scale: 2,
    );
    final context = tester.element(find.byType(ProfilePage));
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.read(context);

    expect(find.text('Lia Torres').hitTestable(), findsOneWidget);
    await _tap(tester, find.text(strings.profileEdit));
    await _write(tester, 1, 'theopark');
    await _write(tester, 4, 'invalid-address');
    await _tap(tester, find.text(strings.manageSaveChanges));
    expect(find.text(strings.profileUsernameTaken), findsOneWidget);
    expect(find.text(strings.profileInvalidLink), findsOneWidget);
    expect(repository.currentUser.username, 'liatorres');

    await _write(tester, 0, 'Lia  Maker');
    await _write(tester, 1, 'lia_maker');
    await _write(tester, 2, 'Explorando projetos locais.');
    await _write(tester, 4, 'https://lia-maker.example');
    await _tap(tester, find.widgetWithText(FilterChip, 'Python'));
    await _tap(tester, find.text(strings.manageSaveChanges));
    expect(Router.of(context).routerDelegate.currentConfiguration, '/profile');
    expect(find.text('@lia_maker'), findsWidgets);
    expect(repository.search('lia_maker').users.single.id, 'lia');

    await _scrollProfileToTop(tester);
    await _tap(tester, _tab(strings.profileAbout, skipOffstage: false));
    expect(
      find.descendant(
        of: find.byType(ProfilePage),
        matching: find.text('Python', skipOffstage: false),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    await _tap(tester, find.text(strings.profileWebsite, skipOffstage: false));
    expect(find.text('https://lia-maker.example'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.text(strings.profileFavorites, skipOffstage: false),
      findsOneWidget,
    );

    await _scrollProfileToTop(tester);
    await _tap(tester, find.text(strings.profileEdit));
    await _write(tester, 0, 'Rascunho');
    final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
    await _tap(tester, find.widgetWithText(OutlinedButton, cancel));
    expect(repository.currentUser.name, 'Lia  Maker');
    expect(
      find.text(strings.profileFavorites, skipOffstage: false),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'desktop discovery opens a profile and preserves its project tab',
    (tester) async {
      await _open(
        tester,
        '/explore',
        const Size(1440, 900),
        const Locale('en'),
      );
      await _tap(tester, find.widgetWithText(TextButton, 'Theo Park'));
      final context = tester.element(find.byType(ProfilePage));
      final strings = AppLocalizations.of(context);
      final repository = DemoSessionScope.read(context);
      final before = repository.followerCountFor('theo');
      expect(find.text('@theopark'), findsWidgets);
      await _tap(
        tester,
        find.widgetWithText(FilledButton, strings.profileFollow),
      );
      expect(repository.isFollowing('theo'), isTrue);
      expect(repository.followerCountFor('theo'), before + 1);
      await _tap(tester, _tab(strings.profileProjects));
      await _tap(tester, find.text('Open Streets'));
      expect(find.byType(ProjectDetailsPage), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Open Streets'), findsOneWidget);
      await _tap(
        tester,
        find.widgetWithText(FilledButton, strings.profileUnfollow),
      );
      expect(repository.followerCountFor('theo'), before);
      await _tap(tester, find.byType(BackButton));
      expect(find.widgetWithText(TextButton, 'Theo Park'), findsOneWidget);

      await _tap(tester, find.text(strings.searchLabel));
      await tester.enterText(find.byType(TextField), 'Theo Park');
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(ExpansionTile, 'Theo Park'));
      await _tap(tester, find.text(strings.profileOpen('Theo Park')));
      expect(find.text('@theopark'), findsWidgets);
      await _tap(tester, find.byType(BackButton));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Theo Park',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows session posts and projects from the same repository', (
    tester,
  ) async {
    await _open(tester, '/profile', const Size(1440, 900), const Locale('en'));
    final context = tester.element(find.byType(ProfilePage));
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.read(context);
    repository.publishPost(body: 'New session profile post.');
    repository.saveProject(
      title: 'New session profile project',
      description: 'Project in the shared demo repository.',
      category: TechnologyCategory.web,
      tagIds: ['web'],
      status: ProjectStatus.planning,
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('New session profile post.'));
    expect(find.byType(FeedPostDetails), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(Router.of(context).routerDelegate.currentConfiguration, '/profile');
    await _scrollProfileToTop(tester);
    await _tap(tester, _tab(strings.profileProjects));
    expect(find.text('New session profile project'), findsOneWidget);
    await _tap(tester, find.widgetWithText(TextButton, strings.navHome));
    await _tap(tester, find.byTooltip(strings.profileOpen('Rafa Nunes')));
    expect(find.text('@rafanunes'), findsWidgets);
    await _tap(tester, find.byType(BackButton));
    expect(Router.of(context).routerDelegate.currentConfiguration, '/home');
  });
}
