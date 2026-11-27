import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/data/local/community_search.dart';
import 'package:devsee_app/data/models/community_models.dart';
import 'package:devsee_app/data/models/technology_category.dart';
import 'package:devsee_app/features/explore/explore_page.dart';
import 'package:devsee_app/features/explore/explore_search_page.dart';
import 'package:devsee_app/features/home/feed_post_details.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppLocalizations> _open(
  WidgetTester tester,
  Size size,
  Locale locale, {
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
  final strings = AppLocalizations.of(tester.element(find.byType(ExplorePage)));
  await tester.tap(find.widgetWithText(OutlinedButton, strings.searchLabel));
  await tester.pumpAndSettle();
  return strings;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _select<T>(WidgetTester tester, String option) async {
  await _tap(tester, find.byType(DropdownButtonFormField<T>));
  final item = find.text(option).hitTestable().last;
  await _tap(tester, item);
}

void main() {
  testWidgets('mobile updates search, opens a post and restores the query', (
    tester,
  ) async {
    final strings = await _open(
      tester,
      const Size(320, 568),
      const Locale('pt', 'BR'),
      scale: 2,
    );
    expect(find.text(strings.searchReady), findsOneWidget);
    final field = find.byType(TextField);
    await tester.enterText(field, 'xxxyyyzz');
    await tester.pumpAndSettle();
    expect(find.text(strings.searchEmpty), findsOneWidget);
    await tester.enterText(field, 'wiring labels not present');
    await tester.pumpAndSettle();
    expect(find.text(strings.searchEmpty), findsOneWidget);
    await tester.enterText(field, 'botao pressionado');
    await tester.pumpAndSettle();
    final post = find.byKey(const ValueKey('button-debounce'));
    final scroll = find
        .descendant(
          of: find.byType(ExploreSearchPage),
          matching: find.byType(Scrollable),
        )
        .first;
    final author = find.descendant(of: post, matching: find.text('Rafa Nunes'));
    await tester.scrollUntilVisible(author, 220, scrollable: scroll);
    await _tap(tester, author);
    expect(find.byType(FeedPostDetails), findsOneWidget);
    expect(find.text('button_debounce.ino'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(field).controller?.text,
      'botao pressionado',
    );
    expect(author.hitTestable(), findsOneWidget);
    final clear = find.byTooltip(strings.searchClear);
    await tester.scrollUntilVisible(clear, -220, scrollable: scroll);
    await _tap(tester, clear);
    expect(find.text(strings.searchReady), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'desktop combines filters and opens local project and technology previews',
    (tester) async {
      final strings = await _open(
        tester,
        const Size(1440, 900),
        const Locale('en'),
      );
      expect(
        tester
            .getTopLeft(find.byType(DropdownButtonFormField<ProjectStatus>))
            .dy,
        tester
            .getTopLeft(
              find.byType(DropdownButtonFormField<TechnologyCategory>),
            )
            .dy,
      );
      await _select<TechnologyCategory>(tester, strings.exploreIoT);
      await _select<String>(tester, 'ESP32');
      await _select<SearchContentType>(tester, strings.searchProjects);
      await _select<ProjectStatus>(tester, strings.searchInProgress);
      final soil = find.widgetWithText(ExpansionTile, 'MyGarden');
      expect(soil, findsOneWidget);
      expect(find.widgetWithText(ExpansionTile, 'Tiny Rover'), findsNothing);
      await _tap(tester, soil);
      expect(find.textContaining('sensor capacitivo'), findsOneWidget);
      await _tap(tester, find.text(strings.projectsOpen('MyGarden')));
      expect(find.text(strings.projectDevLogs), findsOneWidget);
      expect(find.text('Painel de umidade no Flutter'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.textContaining('sensor capacitivo'), findsOneWidget);
      await _select<ProjectStatus>(tester, strings.searchCompleted);
      expect(find.text(strings.searchEmpty), findsOneWidget);
      await _tap(
        tester,
        find.widgetWithText(TextButton, strings.searchClearFilters),
      );
      expect(find.text(strings.searchReady), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Theo Park');
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(ExpansionTile, 'Theo Park'));
      expect(find.textContaining('accessible maps'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(ExpansionTile, 'Flutter'));
      await _tap(
        tester,
        find.widgetWithText(OutlinedButton, strings.searchBrowseTechnology),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        '',
      );
      expect(find.widgetWithText(ExpansionTile, 'Tool Shelf'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
