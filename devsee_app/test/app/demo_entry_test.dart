import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppLocalizations> _open(
  WidgetTester tester,
  String path, {
  required Locale locale,
  required Size size,
}) async {
  final platform = tester.binding.platformDispatcher;
  platform.defaultRouteNameTestValue = path;
  platform.textScaleFactorTestValue = 2;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(platform.clearDefaultRouteNameTestValue);
  addTearDown(platform.clearTextScaleFactorTestValue);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(DevSeeApp(locale: locale));
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(Scaffold)));
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Finder _button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
);

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String label, String value) async {
  final finder = _field(label);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pumpAndSettle();
}

String _value(WidgetTester tester, String label) =>
    tester.widget<TextField>(_field(label)).controller!.text;

void main() {
  for (final (locale, size) in [
    (const Locale('en'), const Size(1280, 800)),
    (const Locale('pt', 'BR'), const Size(320, 568)),
  ]) {
    testWidgets('validates Login and opens Demo in ${locale.toLanguageTag()}', (
      tester,
    ) async {
      final strings = await _open(tester, '/login', locale: locale, size: size);
      final login = _button(strings.authLogin);
      final password = _field(strings.authPassword);
      await _press(tester, login);
      expect(find.text(strings.authRequired), findsNWidgets(2));
      await _type(tester, strings.authEmail, 'broken');
      await _type(tester, strings.authPassword, 'sample password');
      expect(tester.widget<TextField>(password).obscureText, isTrue);
      await _press(tester, find.byTooltip(strings.authShowPassword));
      expect(tester.widget<TextField>(password).obscureText, isFalse);
      expect(_value(tester, strings.authPassword), 'sample password');
      await _press(tester, find.byTooltip(strings.authHidePassword));
      expect(tester.widget<TextField>(password).obscureText, isTrue);
      await _press(tester, login);
      expect(find.text(strings.authInvalidEmail), findsOneWidget);
      await _type(tester, strings.authEmail, 'sample@example.test');
      await tester.ensureVisible(password);
      await tester.tap(password);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text(strings.authValidated), findsOneWidget);
      expect(_value(tester, strings.authPassword), isEmpty);
      expect(find.byType(IndexedStack), findsNothing);
      await _press(tester, _button(strings.authDemo));
      expect(find.byType(IndexedStack), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'validates Register and recovery in ${locale.toLanguageTag()}',
      (tester) async {
        final strings = await _open(
          tester,
          '/login',
          locale: locale,
          size: size,
        );
        await _type(tester, strings.authPassword, 'discarded on navigation');
        await _press(tester, _button(strings.authRegister));
        final register = _button(strings.authRegister);
        await _press(tester, register);
        expect(find.text(strings.authRequired), findsNWidgets(5));
        await _type(tester, strings.authName, 'Sample Person');
        await _type(tester, strings.authUsername, 'sample name');
        await _type(tester, strings.authEmail, 'sample@example.test');
        await _type(tester, strings.authPassword, 'short');
        await _type(tester, strings.authConfirm, 'mismatch');
        await _press(tester, register);
        expect(find.text(strings.authInvalidUsername), findsOneWidget);
        expect(find.text(strings.authShortPassword), findsOneWidget);
        expect(find.text(strings.authMismatch), findsOneWidget);
        await _type(tester, strings.authUsername, 'sample_name');
        await _type(tester, strings.authPassword, 'sample password');
        await _type(tester, strings.authConfirm, 'sample password');
        await _press(tester, register);
        expect(find.text(strings.authValidated), findsOneWidget);
        expect(_value(tester, strings.authPassword), isEmpty);
        expect(_value(tester, strings.authConfirm), isEmpty);
        await _press(tester, _button(strings.authBackToLogin));
        expect(_value(tester, strings.authPassword), isEmpty);

        await _press(tester, _button(strings.authForgot));
        final checkEmail = _button(strings.authCheckEmail);
        expect(find.byType(TextField), findsOneWidget);
        await _type(tester, strings.authEmail, 'invalid');
        await _press(tester, checkEmail);
        expect(find.text(strings.authInvalidEmail), findsOneWidget);
        await _type(tester, strings.authEmail, 'sample@example.test');
        await _press(tester, checkEmail);
        expect(find.text(strings.authRecoveryValidated), findsOneWidget);
        expect(_value(tester, strings.authEmail), isEmpty);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(_button(strings.authDemo), findsOneWidget);
        await _press(tester, _button(strings.authDemo));
        expect(find.byType(IndexedStack), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
