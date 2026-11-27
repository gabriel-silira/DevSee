import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/app/navigation/main_destination.dart';
import 'package:devsee_app/app/navigation/main_shell.dart';
import 'package:devsee_app/app/navigation/mobile_shell.dart';
import 'package:devsee_app/app/navigation/side_navigation.dart';
import 'package:devsee_app/app/theme/devsee_tokens.dart';
import 'package:devsee_app/features/create_post/create_post_page.dart';
import 'package:devsee_app/features/home/home_feed.dart';
import 'package:devsee_app/features/profile/profile_page.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void _viewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Finder _contentText(String title) =>
    find.descendant(of: find.byType(IndexedStack), matching: find.text(title));

Finder _sideButtons() => find.descendant(
  of: find.byType(SideNavigation),
  matching: find.byType(TextButton),
);

void main() {
  testWidgets('keeps the active route and mounted page across breakpoints', (
    tester,
  ) async {
    _viewport(tester, const Size(320, 640));
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/projects';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const DevSeeApp());
    await tester.pumpAndSettle();
    final original = tester.element(_contentText('Projects'));

    for (final width in [599, 600, 820, 1023, 1024, 1440, 2560, 375]) {
      tester.view.physicalSize = Size(width.toDouble(), 800);
      await tester.pumpAndSettle();
      expect(tester.element(_contentText('Projects')), same(original));
      expect(_contentText('Projects').hitTestable(), findsOneWidget);
      expect(
        tester.getSize(find.byType(IndexedStack).first).width,
        lessThanOrEqualTo(DevSeeLayout.maxContentWidth),
      );
      if (width < 600) {
        expect(find.byType(MobileNavigationBar), findsOneWidget);
        expect(find.byType(SideNavigation), findsNothing);
      } else {
        expect(find.byType(MobileNavigationBar), findsNothing);
        expect(
          tester.widget<SideNavigation>(find.byType(SideNavigation)).expanded,
          width >= 1024,
        );
        expect(
          tester.getSemantics(_sideButtons().at(3)).flagsCollection.isSelected,
          Tristate.isTrue,
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  for (final width in [768.0, 1280.0]) {
    for (final locale in [const Locale('en'), const Locale('pt', 'BR')]) {
      testWidgets(
        'navigates at ${width}px in ${locale.toLanguageTag()} with large text, mouse and keyboard',
        (tester) async {
          _viewport(tester, Size(width, 720));
          tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(
            tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
          );
          tester.binding.platformDispatcher.defaultRouteNameTestValue =
              '/projects';
          addTearDown(
            tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
          );
          await tester.pumpWidget(DevSeeApp(locale: locale));
          await tester.pumpAndSettle();
          final strings = AppLocalizations.of(
            tester.element(find.byType(MainShell)),
          );
          final buttons = _sideButtons();
          final explore = buttons.at(MainDestination.explore.index);
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(tester.getCenter(explore));
          await tester.pump(const Duration(seconds: 1));
          final ink = tester.widget<InkWell>(
            find.descendant(of: explore, matching: find.byType(InkWell)),
          );
          expect(ink.statesController!.value, contains(WidgetState.hovered));
          expect(
            ink.overlayColor!.resolve({WidgetState.hovered})?.a,
            greaterThan(0),
          );
          await mouse.removePointer();
          for (var step = 0; step < 20; step++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pumpAndSettle();
            if (ink.statesController!.value.contains(WidgetState.focused)) {
              break;
            }
          }
          expect(ink.statesController!.value, contains(WidgetState.focused));
          expect(
            tester.widget<TextButton>(explore).style!.side!.resolve({
              WidgetState.focused,
            }),
            DevSeeShape.focus,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(
            _contentText(strings.navExplore).hitTestable(),
            findsOneWidget,
          );
          for (final item in MainDestination.values) {
            final button = buttons.at(item.index);
            expect(
              tester.getSize(button).shortestSide,
              greaterThanOrEqualTo(48),
            );
            await tester.tap(button);
            await tester.pumpAndSettle();
            expect(
              (switch (item) {
                MainDestination.home => find.byType(HomeFeed),
                MainDestination.create => find.byType(CreatePostPage),
                MainDestination.profile => find.byType(ProfilePage),
                _ => _contentText(item.label(strings)),
              }).hitTestable(),
              findsOneWidget,
            );
            final semantics = tester.getSemantics(button);
            expect(semantics.label, item.label(strings));
            expect(semantics.flagsCollection.isSelected, Tristate.isTrue);
          }
          if (width >= 1024) {
            expect(find.text(strings.navDemoProfile), findsOneWidget);
            expect(
              find.descendant(
                of: find.byType(SideNavigation),
                matching: find.byTooltip(strings.navSettings),
              ),
              findsOneWidget,
            );
          }
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.byType(HomeFeed).hitTestable(), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('scrolls short sidebars and fits an optional desktop column', (
    tester,
  ) async {
    _viewport(tester, const Size(1024, 320));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: MainShell(
          home: const SizedBox.shrink(),
          explore: const SizedBox.shrink(),
          create: const SizedBox.shrink(),
          projects: const SizedBox.shrink(),
          profile: const SizedBox.shrink(),
          onSettings: () {},
          destination: MainDestination.home,
          onDestinationSelected: (_) {},
          secondaryColumn: const SizedBox(key: ValueKey('secondary')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final secondary = find.byKey(const ValueKey('secondary'));
    expect(tester.getSize(secondary).width, DevSeeLayout.secondaryColumnWidth);
    expect(
      tester.getRect(find.byType(IndexedStack)).right,
      lessThan(tester.getRect(secondary).left),
    );
    await tester.ensureVisible(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Demo profile').hitTestable(), findsOneWidget);
    tester.view.physicalSize = const Size(800, 320);
    await tester.pumpAndSettle();
    expect(secondary, findsNothing);
    await tester.ensureVisible(_sideButtons().last);
    expect(_sideButtons().last.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
