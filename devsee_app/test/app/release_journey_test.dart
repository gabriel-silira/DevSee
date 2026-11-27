import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/app/navigation/main_destination.dart';
import 'package:devsee_app/app/navigation/mobile_shell.dart';
import 'package:devsee_app/app/navigation/side_navigation.dart';
import 'package:devsee_app/features/profile/profile_page.dart';
import 'package:devsee_app/features/settings/settings_page.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _navigate(WidgetTester tester, MainDestination destination) {
  final navigation = find.byWidgetPredicate(
    (widget) => widget is MobileNavigationBar || widget is SideNavigation,
  );
  final buttons = find.descendant(
    of: navigation,
    matching: find.byType(TextButton),
  );
  return _tap(tester, buttons.at(destination.index));
}

Future<AppLocalizations> _switchLanguage(
  WidgetTester tester,
  String language,
) async {
  await _navigate(tester, MainDestination.profile);
  final profile = tester.element(find.byType(ProfilePage));
  final settings = find.descendant(
    of: find.byType(ProfilePage),
    matching: find.byTooltip(AppLocalizations.of(profile).navSettings),
  );
  await _tap(tester, settings);
  final page = tester.element(find.byType(SettingsPage));
  final route = ModalRoute.of(page);
  await _tap(tester, find.widgetWithText(ChoiceChip, language));
  expect(ModalRoute.of(page), same(route));
  final strings = AppLocalizations.of(page);
  expect(find.text(strings.navSettings), findsOneWidget);
  await _tap(tester, find.byType(BackButton));
  expect(tester.element(find.byType(ProfilePage)), same(profile));
  return strings;
}

void main() {
  for (final size in const [
    Size(360, 800),
    Size(390, 844),
    Size(768, 1024),
    Size(1024, 768),
    Size(1440, 900),
  ]) {
    testWidgets('bilingual session journey at ${size.width.toInt()} px', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      final platform = tester.binding.platformDispatcher;
      platform.localeTestValue = const Locale('pt', 'BR');
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(platform.clearLocaleTestValue);

      await tester.pumpWidget(const DevSeeApp());
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Skip'));
      await _tap(tester, find.text('Continue in Demo Mode'));
      var strings = AppLocalizations.of(tester.element(find.text('For You')));
      for (final language in ['en', 'pt_BR']) {
        expect(strings.localeName, language);
        await _navigate(tester, MainDestination.explore);
        await _tap(tester, find.text('MyGarden'));
        await _tap(tester, find.text(strings.projectViewDevLogs));
        expect(find.text(strings.projectDevLogs).hitTestable(), findsOneWidget);
        expect(find.text('Painel de umidade no Flutter'), findsOneWidget);
        await _tap(tester, find.byType(BackButton));
        await _navigate(tester, MainDestination.create);
        final field = find.descendant(
          of: find.byKey(const ValueKey('compose-body')),
          matching: find.byType(TextField),
        );
        final body = 'MyGarden · $language';
        await tester.ensureVisible(field);
        await tester.enterText(field, body);
        await tester.pumpAndSettle();
        await _tap(
          tester,
          find.widgetWithText(FilledButton, strings.composePublish),
        );
        expect(find.text(body), findsOneWidget);
        strings = await _switchLanguage(
          tester,
          language == 'en'
              ? strings.languagePortugueseBrazil
              : strings.languageEnglish,
        );
        await _navigate(tester, MainDestination.home);
        expect(find.text(strings.feedForYou), findsOneWidget);
        expect(find.text(body), findsOneWidget);
      }
      expect(strings.localeName, 'en');
      expect(tester.takeException(), isNull);
    });
  }
}
