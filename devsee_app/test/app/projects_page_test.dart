import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/data/models/community_models.dart';
import 'package:devsee_app/features/projects/project_details_page.dart';
import 'package:devsee_app/features/projects/project_editor_page.dart';
import 'package:devsee_app/features/projects/projects_page.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;

Future<void> _open(
  WidgetTester tester,
  Size size,
  Locale locale, {
  double scale = 1,
  String path = '/projects',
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

Finder _card(String id) => find.byKey(ValueKey(id));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _status(WidgetTester tester, String label) async {
  await _tap(tester, find.byType(DropdownButtonFormField<ProjectStatus>));
  await _tap(tester, find.text(label).hitTestable().last);
}

void main() {
  testWidgets(
    'mobile sections and status filter preserve the project context',
    (tester) async {
      await _open(
        tester,
        const Size(320, 568),
        const Locale('pt', 'BR'),
        scale: 2,
      );
      final page = find.byType(ProjectsPage);
      final strings = AppLocalizations.of(tester.element(page));
      expect(_card('open-streets'), findsOneWidget);
      expect(_card('river-notebook'), findsOneWidget);
      expect(
        tester.getTopLeft(_card('open-streets')).dy,
        greaterThan(tester.getTopLeft(_card('river-notebook')).dy),
      );
      await _status(tester, strings.projectsPlanning);
      expect(_card('open-streets'), findsOneWidget);
      expect(_card('river-notebook'), findsNothing);
      final title = find.descendant(
        of: _card('open-streets'),
        matching: find.text('Open Streets'),
      );
      await tester.ensureVisible(title);
      await tester.pumpAndSettle();
      final projectsScroll = find.descendant(
        of: page,
        matching: find.byType(Scrollable),
      );
      final offset = tester
          .state<ScrollableState>(projectsScroll)
          .position
          .pixels;
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(find.byType(ProjectDetailsPage), findsOneWidget);
      expect(find.text(strings.projectDevLogs), findsOneWidget);
      expect(find.text('Open Streets'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(_card('river-notebook'), findsNothing);
      expect(
        tester.state<ScrollableState>(projectsScroll).position.pixels,
        offset,
      );

      await _status(tester, strings.searchCompleted);
      expect(_card('river-notebook'), findsOneWidget);
      await _tap(tester, find.widgetWithText(ChoiceChip, strings.projectsMine));
      expect(find.text(strings.projectsEmpty), findsOneWidget);
      await _status(tester, strings.searchInProgress);
      final soil = _card('soil-signal');
      expect(soil, findsOneWidget);
      expect(
        find.descendant(of: soil, matching: find.byType(Image)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: soil,
          matching: find.text(strings.projectsCreator('Lia Torres')),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('desktop grid reacts to authors followed and local updates', (
    tester,
  ) async {
    await _open(tester, const Size(1440, 900), const Locale('en'));
    final page = find.byType(ProjectsPage);
    final context = tester.element(page);
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.read(context);
    expect(
      tester.getTopLeft(_card('open-streets')).dy,
      tester.getTopLeft(_card('river-notebook')).dy,
    );
    expect(
      tester.getTopLeft(_card('open-streets')).dx,
      greaterThan(tester.getTopLeft(_card('river-notebook')).dx),
    );
    await _tap(
      tester,
      find.widgetWithText(ChoiceChip, strings.projectsFollowing),
    );
    expect(_card('tiny-rover'), findsOneWidget);
    expect(_card('leaf-lens'), findsOneWidget);
    await _status(tester, strings.projectsPaused);
    expect(_card('tiny-rover'), findsNothing);
    expect(_card('leaf-lens'), findsOneWidget);
    repository.setFollowing('maya', false);
    await tester.pumpAndSettle();
    expect(_card('leaf-lens'), findsNothing);
    await _tap(
      tester,
      find.widgetWithText(ChoiceChip, strings.projectsDiscover),
    );
    expect(_card('leaf-lens'), findsOneWidget);
    await _status(tester, strings.searchAll);
    final update = repository.publishPost(
      kind: PostKind.projectUpdate,
      body: 'The new project update appears in Projects.',
      projectId: 'leaf-lens',
    );
    await tester.pumpAndSettle();
    expect(repository.projectUpdatedAt('leaf-lens'), update.createdAt);
    final timestamp = strings.projectsUpdated(
      DateFormat.yMMMd('en').format(update.createdAt.toLocal()),
    );
    expect(
      find.descendant(of: _card('leaf-lens'), matching: find.text(timestamp)),
      findsOneWidget,
    );

    await _tap(
      tester,
      find.widgetWithText(FilledButton, strings.projectsCreate),
    );
    expect(find.byType(ProjectEditorPage), findsOneWidget);
    expect(find.text(strings.manageProjectName), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(page.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unknown project URL offers a localized way back', (
    tester,
  ) async {
    await _open(
      tester,
      const Size(800, 600),
      const Locale('pt', 'BR'),
      path: '/projects/not-found',
    );
    expect(find.text('Projeto indisponível'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectsPage), findsOneWidget);
  });
}
