import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/data/models/community_models.dart';
import 'package:devsee_app/data/models/technology_category.dart';
import 'package:devsee_app/features/projects/project_cover.dart';
import 'package:devsee_app/features/projects/project_details_page.dart';
import 'package:devsee_app/features/projects/project_editor_page.dart';
import 'package:devsee_app/features/projects/projects_page.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(
  WidgetTester tester,
  Size size,
  Locale locale, {
  String path = '/projects',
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

Future<void> _type(WidgetTester tester, int index, String text) async {
  final field = find.byType(TextFormField).at(index);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _select<T>(WidgetTester tester, String label) async {
  await _tap(tester, find.byType(DropdownButtonFormField<T>));
  await _tap(tester, find.text(label).hitTestable().last);
}

void main() {
  testWidgets('creates, edits and logs a project on a wide screen', (
    tester,
  ) async {
    await _open(tester, const Size(1440, 900), const Locale('en'));
    final projects = find.byType(ProjectsPage);
    final context = tester.element(projects);
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.read(context);
    final create = find.widgetWithText(FilledButton, strings.projectsCreate);
    await _tap(tester, create);
    final editor = find.byType(ProjectEditorPage);
    expect(editor, findsOneWidget);
    await _tap(tester, create);
    expect(find.text(strings.manageFieldRequired), findsNWidgets(2));
    expect(find.text(strings.manageSelectionRequired), findsNWidgets(2));
    expect(find.text(strings.manageTechnologiesRequired), findsOneWidget);
    expect(repository.projects(), hasLength(6));

    await _type(tester, 0, ' Workshop Map ');
    await _type(tester, 1, '  A map of tool-sharing workshops. ');
    await _select<TechnologyCategory>(tester, strings.exploreWeb);
    await _select<ProjectStatus>(tester, strings.projectsPlanning);
    await _tap(tester, find.widgetWithText(FilterChip, 'React'));
    await _tap(tester, find.widgetWithText(ChoiceChip, strings.composeRover));
    expect(find.byType(ProjectPhoto), findsOneWidget);
    await _tap(tester, create);

    final project = repository.projects().last;
    final myProjects = find.widgetWithText(ChoiceChip, strings.projectsMine);
    expect(tester.widget<ChoiceChip>(myProjects).selected, isTrue);
    expect(project.title, 'Workshop Map');
    expect(project.category, TechnologyCategory.web);
    expect(project.cover, PostImage.rover);
    await _tap(tester, find.text(project.title));
    expect(find.byType(ProjectDetailsPage), findsOneWidget);
    expect(find.text(strings.projectEmptyTimeline), findsOneWidget);
    await _tap(tester, find.text(strings.manageEditProject));
    expect(find.text('Workshop Map'), findsOneWidget);
    await _type(tester, 0, 'Discarded edit');
    await _tap(
      tester,
      find.widgetWithText(
        OutlinedButton,
        MaterialLocalizations.of(context).cancelButtonLabel,
      ),
    );
    expect(repository.projectById(project.id)?.title, 'Workshop Map');
    await _tap(tester, find.text(strings.manageEditProject));
    await _type(tester, 0, 'Workshop Directory');
    await _select<ProjectStatus>(tester, strings.searchInProgress);
    await _tap(tester, find.text(strings.manageSaveChanges));
    expect(repository.projectById(project.id)?.title, 'Workshop Directory');
    expect(find.text('Workshop Directory'), findsOneWidget);

    await _tap(tester, find.text(strings.manageAddDevLog));
    expect(find.byType(DevLogEditorPage), findsOneWidget);
    await _tap(tester, find.text(strings.manageSaveDevLog));
    expect(find.text(strings.manageFieldRequired), findsNWidgets(2));
    expect(find.text(strings.manageSelectionRequired), findsOneWidget);
    await _type(tester, 0, 'Keyboard walkthrough');
    await _type(
      tester,
      1,
      'Checked focus order on the first directory screen.',
    );
    await _select<DevLogStage>(tester, strings.devLogTesting);
    final dateButton = find.textContaining('${strings.manageDate} ·');
    await _tap(tester, dateButton);
    final datePicker = find.byType(DatePickerDialog);
    expect(datePicker, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(datePicker, findsNothing);
    expect(find.byType(DevLogEditorPage), findsOneWidget);
    await _tap(tester, dateButton);
    final picker = tester.widget<DatePickerDialog>(datePicker);
    final currentDate = picker.initialDate!;
    final day = currentDate.day == 15 ? 14 : 15;
    await _tap(
      tester,
      find.descendant(of: datePicker, matching: find.text('$day')),
    );
    final material = MaterialLocalizations.of(tester.element(datePicker));
    await _tap(tester, find.text(material.okButtonLabel));
    await _tap(tester, find.text(strings.manageSaveDevLog));
    expect(repository.devLogFor(project.id).single.stage, DevLogStage.testing);
    expect(
      repository.devLogFor(project.id).single.createdAt.toLocal().day,
      day,
    );
    expect(find.text('Keyboard walkthrough'), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(find.text('Workshop Directory'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('discards drafts in Portuguese with large text', (tester) async {
    await _open(
      tester,
      const Size(320, 568),
      const Locale('pt', 'BR'),
      scale: 2,
    );
    final projects = find.byType(ProjectsPage);
    final context = tester.element(projects);
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.read(context);
    final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
    await _tap(tester, find.text(strings.projectsCreate));
    await _type(tester, 0, 'Rascunho');
    await _tap(tester, find.widgetWithText(OutlinedButton, cancel));
    expect(repository.projects(), hasLength(6));

    await _tap(tester, find.text(strings.projectsMine));
    await _tap(tester, find.text('MyGarden'));
    expect(find.text(strings.manageEditProject), findsNothing);
    final initialCount = repository.devLogFor('soil-signal').length;
    await _tap(tester, find.text(strings.manageAddDevLog));
    await _type(tester, 0, 'Atualização descartada');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDetailsPage), findsOneWidget);
    expect(repository.devLogFor('soil-signal'), hasLength(initialCount));
    expect(tester.takeException(), isNull);
  });
}
