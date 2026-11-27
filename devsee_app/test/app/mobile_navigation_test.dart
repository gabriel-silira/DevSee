import 'dart:ui' show Tristate;

import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/app/theme/devsee_tokens.dart';
import 'package:devsee_app/features/create_post/create_post_page.dart';
import 'package:devsee_app/features/home/home_feed.dart';
import 'package:devsee_app/features/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _button(String label) => find.widgetWithText(TextButton, label);

void _useMobileViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void _expectDestination(WidgetTester tester, String label) {
  final button = _button(label);
  final heading = find.descendant(
    of: find.byType(IndexedStack),
    matching: switch (label) {
      'Home' => find.byType(HomeFeed),
      'Create' => find.byType(CreatePostPage),
      'Profile' => find.byType(ProfilePage),
      _ => find.text(label),
    },
  );
  expect(heading.hitTestable(), findsOneWidget);
  expect(
    tester.getSemantics(button).flagsCollection.isSelected,
    Tristate.isTrue,
  );
}

void main() {
  testWidgets('opens in English on a Brazilian Portuguese device', (
    tester,
  ) async {
    _useMobileViewport(tester);
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/home';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    tester.binding.platformDispatcher.localeTestValue = const Locale(
      'pt',
      'BR',
    );
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
    await tester.pumpWidget(const DevSeeApp());
    await tester.pumpAndSettle();

    _expectDestination(tester, 'Home');
    for (final label in ['Explore', 'Create', 'Projects', 'Profile']) {
      await tester.tap(_button(label));
      await tester.pumpAndSettle();
      _expectDestination(tester, label);
      expect(
        tester.getSemantics(_button('Home')).flagsCollection.isSelected,
        Tristate.isFalse,
      );
    }
    final createIndicator = tester.widget<AnimatedContainer>(
      find.descendant(
        of: _button('Create'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(
      (createIndicator.decoration as BoxDecoration).color,
      DevSeeColors.primary,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    _expectDestination(tester, 'Home');
  });

  testWidgets(
    'opens a direct route and preserves mounted destinations on locale changes',
    (tester) async {
      _useMobileViewport(tester);
      tester.binding.platformDispatcher.defaultRouteNameTestValue = '/projects';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      await tester.pumpWidget(const DevSeeApp());
      await tester.pumpAndSettle();
      _expectDestination(tester, 'Projects');
      final projectsScroll = find.descendant(
        of: find.ancestor(
          of: find.text('Projects').first,
          matching: find.byType(SingleChildScrollView),
        ),
        matching: find.byType(Scrollable),
      );
      final originalState = tester.state<ScrollableState>(projectsScroll);

      await tester.tap(_button('Explore'));
      await tester.pumpAndSettle();
      await tester.tap(_button('Projects'));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(projectsScroll),
        same(originalState),
      );

      await tester.pumpWidget(const DevSeeApp(locale: Locale('pt', 'BR')));
      await tester.pumpAndSettle();
      _expectDestination(tester, 'Projetos');
      expect(
        tester.state<ScrollableState>(find.byType(Scrollable)),
        same(originalState),
      );
    },
  );

  testWidgets(
    'fits Portuguese at 320 px and 200% text with safe areas and keyboard focus',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      tester.view.viewPadding = tester.view.padding = const FakeViewPadding(
        top: 24,
        bottom: 32,
      );
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      tester.binding.platformDispatcher.defaultRouteNameTestValue = '/projects';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      await tester.pumpWidget(const DevSeeApp(locale: Locale('pt', 'BR')));
      await tester.pumpAndSettle();

      for (final label in [
        'Início',
        'Explorar',
        'Criar',
        'Projetos',
        'Perfil',
      ]) {
        final bounds = tester.getRect(_button(label));
        expect(bounds.height, greaterThanOrEqualTo(48));
        expect(bounds.width, greaterThanOrEqualTo(48));
        expect(bounds.bottom, lessThanOrEqualTo(448));
        expect(_button(label).hitTestable(), findsOneWidget);
      }

      final explore = _button('Explorar');
      final ink = tester.widget<InkWell>(
        find.descendant(of: explore, matching: find.byType(InkWell)),
      );
      for (var step = 0; step < 20; step++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        if (ink.statesController!.value.contains(WidgetState.focused)) {
          break;
        }
      }
      expect(ink.statesController!.value, contains(WidgetState.focused));
      final button = tester.widget<TextButton>(explore);
      expect(
        button.style?.side?.resolve({WidgetState.focused}),
        DevSeeShape.focus,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      _expectDestination(tester, 'Explorar');
      final transition = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(IndexedStack),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(transition.opacity.value, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
