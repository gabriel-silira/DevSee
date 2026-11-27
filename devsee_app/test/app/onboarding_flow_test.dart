import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/features/onboarding/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the text wordmark before opening English onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(const DevSeeApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Dev'), findsOneWidget);
    expect(find.text('See'), findsOneWidget);
    expect(find.bySemanticsLabel('DevSee'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    await tester.pump(const Duration(milliseconds: 740));
    await tester.pumpAndSettle();
    expect(find.text('Discover what devs build.'), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  for (final locale in [const Locale('en'), const Locale('pt', 'BR')]) {
    testWidgets('completes all three steps in ${locale.toLanguageTag()}', (
      tester,
    ) async {
      final english = locale.languageCode == 'en';
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = english
          ? const Size(1280, 800)
          : const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: !english);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(DevSeeApp(locale: locale));
      if (english) {
        await tester.pump(const Duration(milliseconds: 740));
      } else {
        await tester.pump();
      }
      await tester.pumpAndSettle();

      final next = english ? 'Next' : 'Próximo';
      final start = english ? 'Get Started' : 'Começar';
      final first = english
          ? 'Discover what devs build.'
          : 'Descubra o que devs criam.';
      final second = english
          ? 'Share your journey.'
          : 'Compartilhe sua jornada.';
      final last = english ? 'Build together.' : 'Construa em conjunto.';
      expect(find.text(first), findsOneWidget);
      expect(
        find.bySemanticsLabel(english ? 'Page 1 of 3' : 'Página 1 de 3'),
        findsOneWidget,
      );
      if (english) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      } else {
        await tester.ensureVisible(find.text(next));
        await tester.tap(find.text(next));
      }
      await tester.pumpAndSettle();
      expect(find.text(second), findsOneWidget);

      final back = find.byType(BackButtonIcon);
      await tester.ensureVisible(back);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text(first), findsOneWidget);

      await tester.ensureVisible(find.text(first));
      await tester.fling(find.text(first), const Offset(-210, 0), 600);
      await tester.pumpAndSettle();
      expect(find.text(second), findsOneWidget);

      await tester.ensureVisible(find.text(next));
      await tester.tap(find.text(next));
      await tester.pumpAndSettle();
      expect(find.text(last), findsOneWidget);
      expect(
        find.bySemanticsLabel(english ? 'Page 3 of 3' : 'Página 3 de 3'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text(start));
      await tester.tap(find.text(start));
      await tester.pumpAndSettle();
      expect(
        find.text(
          english ? 'Continue in Demo Mode' : 'Continuar no modo demonstração',
        ),
        findsOneWidget,
      );
      expect(find.text(last), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Skip opens the demo entry on a tablet', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/onboarding';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const DevSeeApp());
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Continue in Demo Mode'), findsOneWidget);
    expect(find.text('Discover what devs build.'), findsNothing);
    await tester.tap(find.text('Continue in Demo Mode'));
    await tester.pumpAndSettle();
    expect(find.byType(IndexedStack), findsOneWidget);
  });
}
