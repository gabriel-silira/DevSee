import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/features/projects/project_cover.dart';
import 'package:devsee_app/features/projects/project_details_page.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;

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

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('MyGarden shows its localized timeline on a narrow screen', (
    tester,
  ) async {
    await _open(
      tester,
      '/projects/soil-signal',
      const Size(320, 568),
      const Locale('pt', 'BR'),
      scale: 2,
    );
    final page = find.byType(ProjectDetailsPage);
    final strings = AppLocalizations.of(tester.element(page));
    expect(find.text('MyGarden'), findsOneWidget);
    expect(find.text(strings.projectsCreator('Lia Torres')), findsOneWidget);
    expect(find.text(strings.searchInProgress), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('ESP32'), findsOneWidget);
    expect(find.byType(ProjectPhoto), findsNWidgets(2));
    await _tap(tester, find.text(strings.projectDemoLink));
    expect(find.text('https://mygarden.example/demo'), findsOneWidget);
    final dialog = find.byType(AlertDialog);
    await _tap(
      tester,
      find.descendant(of: dialog, matching: find.byType(TextButton)),
    );

    final jump = find.text(strings.projectViewDevLogs);
    await tester.ensureVisible(jump);
    await tester.pumpAndSettle();
    final scroll = find.descendant(of: page, matching: find.byType(Scrollable));
    final position = tester.state<ScrollableState>(scroll).position;
    final before = position.pixels;
    await tester.tap(jump);
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(before));
    expect(find.text(strings.projectDevLogs).hitTestable(), findsOneWidget);

    final titles = [
      'Painel de umidade no Flutter',
      'Primeiro teste da bomba',
      'Leitura de umidade no ESP32',
      'Leituras de referência',
    ];
    final offsets = titles.map(
      (title) => tester.getTopLeft(find.text(title)).dy,
    );
    expect(offsets, orderedEquals(offsets.toList()..sort()));
    expect(find.text(strings.devLogTesting), findsOneWidget);
    expect(
      find.text(
        DateFormat.yMMMd(strings.localeName).format(DateTime(2026, 10, 12)),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text(titles.last));
    await tester.pumpAndSettle();
    expect(find.text(titles.last).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Open Streets follows and unfollows across project navigation', (
    tester,
  ) async {
    await _open(tester, '/projects', const Size(1440, 900), const Locale('en'));
    final card = find.byKey(const ValueKey('open-streets'));
    await _tap(tester, card);
    final page = find.byType(ProjectDetailsPage);
    final strings = AppLocalizations.of(tester.element(page));
    expect(find.text('Open Streets'), findsOneWidget);
    expect(find.text('React'), findsOneWidget);
    final map = find.text('Map and list in sync');
    final keyboard = find.text('Keyboard traversal map');
    expect(tester.getTopLeft(map).dy, lessThan(tester.getTopLeft(keyboard).dy));
    await _tap(tester, find.text(strings.projectFollow));
    expect(find.text(strings.projectUnfollow), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    await _tap(tester, find.text(strings.projectsFollowing));
    await _tap(tester, card);
    await _tap(tester, find.text(strings.projectUnfollow));
    expect(find.text(strings.projectFollow), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(card, findsNothing);
    await _tap(tester, find.text(strings.projectsDiscover));
    expect(card, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the feed project link opens its timeline and returns to Home', (
    tester,
  ) async {
    await _open(tester, '/home', const Size(1440, 900), const Locale('en'));
    await _tap(tester, find.widgetWithText(TextButton, 'Tiny Rover'));
    expect(find.text('First controlled turn'), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(find.widgetWithText(TextButton, 'Tiny Rover'), findsOneWidget);
  });
}
