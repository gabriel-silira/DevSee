import 'dart:ui' show PointerDeviceKind;

import 'package:devsee_app/app/theme/devsee_theme.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:devsee_app/shared/widgets/devsee_buttons.dart';
import 'package:devsee_app/shared/widgets/devsee_labels.dart';
import 'package:devsee_app/shared/widgets/devsee_overlays.dart';
import 'package:devsee_app/shared/widgets/devsee_text_field.dart';
import 'package:devsee_app/shared/widgets/loading_indicator.dart';
import 'package:devsee_app/shared/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/design_preview_app.dart';

Widget _host(Widget child) => MaterialApp(
  theme: DevSeeTheme.dark,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

double _contrast(Color lighter, Color darker) =>
    (lighter.computeLuminance() + 0.05) / (darker.computeLuminance() + 0.05);

void main() {
  test('control and status colors keep contrast against their surfaces', () {
    final theme = DevSeeTheme.dark;
    final colors = theme.colorScheme;
    final filled = theme.filledButtonTheme.style!;
    final outlined = theme.outlinedButtonTheme.style!;
    final disabled = {WidgetState.disabled};

    expect(_contrast(colors.primary, colors.onPrimary), greaterThan(4.5));
    expect(_contrast(colors.primary, colors.surface), greaterThan(4.5));
    expect(_contrast(colors.secondary, colors.surface), greaterThan(4.5));
    expect(
      _contrast(colors.onSurfaceVariant, colors.surface),
      greaterThan(4.5),
    );
    expect(_contrast(colors.outline, colors.surface), greaterThan(3));
    expect(
      _contrast(
        colors.primary,
        filled.side!.resolve({WidgetState.focused})!.color,
      ),
      greaterThan(3),
    );
    expect(
      _contrast(
        filled.foregroundColor!.resolve(disabled)!,
        filled.backgroundColor!.resolve(disabled)!,
      ),
      greaterThan(4.5),
    );
    for (final style in [filled, outlined]) {
      expect(style.side?.resolve({WidgetState.focused})?.width, 2);
      final hover = style.overlayColor?.resolve({WidgetState.hovered});
      final pressed = style.overlayColor?.resolve({WidgetState.pressed});
      expect(hover, isNotNull);
      expect(pressed, isNotNull);
      expect(hover, isNot(pressed));
    }
    for (final state in [WidgetState.hovered, WidgetState.pressed]) {
      final filledOverlay = filled.overlayColor!.resolve({state})!;
      final outlinedOverlay = outlined.overlayColor!.resolve({state})!;
      expect(
        _contrast(
          Color.alphaBlend(filledOverlay, colors.primary),
          colors.onPrimary,
        ),
        greaterThan(4.5),
      );
      expect(
        _contrast(
          colors.primary,
          Color.alphaBlend(outlinedOverlay, colors.surface),
        ),
        greaterThan(4.5),
      );
    }
  });

  testWidgets(
    'buttons track pointer and keyboard states and block loading taps',
    (tester) async {
      var presses = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: 'Run',
                onPressed: () => presses++,
                focusNode: focus,
              ),
              SecondaryButton(
                label: 'Working',
                onPressed: () => presses++,
                loading: true,
              ),
            ],
          ),
        ),
      );

      final primary = find.byType(FilledButton);
      final secondary = find.byType(OutlinedButton);
      expect(tester.getSize(primary).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(secondary).height, greaterThanOrEqualTo(48));
      final ink = tester.widget<InkWell>(
        find.descendant(of: primary, matching: find.byType(InkWell)),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(primary));
      await tester.pump();
      expect(ink.statesController!.value, contains(WidgetState.hovered));
      await mouse.down(tester.getCenter(primary));
      await tester.pump();
      expect(ink.statesController!.value, contains(WidgetState.pressed));
      await mouse.up();
      await mouse.removePointer();
      expect(presses, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(ink.statesController!.value, contains(WidgetState.focused));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);

      expect(tester.widget<OutlinedButton>(secondary).onPressed, isNull);
      expect(find.byType(LoadingIndicator), findsOneWidget);
      await tester.tap(secondary, warnIfMissed: false);
      expect(presses, 2);
    },
  );

  testWidgets('text field supports validation, editing and disabled focus', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final disabledFocus = FocusNode();
    addTearDown(disabledFocus.dispose);
    await tester.pumpWidget(
      _host(
        Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DevSeeTextField(
                label: 'Sample',
                validator: (value) => value!.isEmpty ? 'Enter a sample' : null,
              ),
              DevSeeTextField(
                label: 'Disabled field',
                enabled: false,
                focusNode: disabledFocus,
              ),
            ],
          ),
        ),
      ),
    );
    final field = find.byType(TextField).first;
    expect(tester.getSize(field).height, greaterThanOrEqualTo(48));
    expect(form.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Enter a sample'), findsOneWidget);
    await tester.enterText(field, 'DevSee');
    expect(form.currentState!.validate(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Enter a sample'), findsNothing);
    await tester.tap(find.byType(TextField).last, warnIfMissed: false);
    expect(disabledFocus.hasFocus, isFalse);
  });

  testWidgets('avatar and badge expose text and reduced motion stays static', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserAvatar(name: 'Marina Costa', initials: 'MC'),
              StatusBadge(label: 'Ready', tone: StatusTone.success),
              LoadingIndicator(),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('MC'), findsOneWidget);
    expect(find.bySemanticsLabel('Marina Costa'), findsOneWidget);
    expect(find.bySemanticsLabel('Ready'), findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    semantics.dispose();
  });

  for (final brazilian in [false, true]) {
    for (final narrow in [false, true]) {
      testWidgets('examples and overlays fit in ${brazilian ? 'pt-BR' : 'en'} '
          'on a ${narrow ? 'narrow' : 'wide'} viewport', (tester) async {
        final size = narrow ? const Size(320, 480) : const Size(1280, 800);
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        if (narrow) {
          tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(
            tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
          );
        }
        await tester.pumpWidget(
          DesignPreviewApp(
            locale: brazilian ? const Locale('pt', 'BR') : const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();
        final strings = AppLocalizations.of(
          tester.element(find.byType(Scaffold)),
        );
        expect(
          find.text(
            brazilian ? 'Exemplos de componentes' : 'Component examples',
          ),
          findsOneWidget,
        );
        expect(find.text(strings.componentEmptyTitle), findsOneWidget);

        final openDialog = find.text(strings.componentOpenDialog);
        await tester.ensureVisible(openDialog);
        await tester.tap(openDialog);
        await tester.pumpAndSettle();
        expect(find.byType(DevSeeDialog), findsOneWidget);
        expect(find.text(strings.componentDialogTitle), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(DevSeeDialog), findsNothing);
        expect(openDialog.hitTestable(), findsOneWidget);

        final openSheet = find.text(strings.componentOpenSheet);
        await tester.ensureVisible(openSheet);
        await tester.tap(openSheet);
        await tester.pumpAndSettle();
        expect(find.byType(DevSeeBottomSheet), findsOneWidget);
        expect(find.text(strings.componentSheetTitle), findsOneWidget);
        final close = find.text(strings.componentClose);
        await tester.ensureVisible(close);
        if (narrow) {
          await tester.tap(close);
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        }
        await tester.pumpAndSettle();
        expect(find.byType(DevSeeBottomSheet), findsNothing);
        expect(openSheet.hitTestable(), findsOneWidget);

        final start = find.text(strings.componentStartLoading);
        final stop = find.text(strings.componentStopLoading);
        await tester.ensureVisible(start);
        await tester.tap(start);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(LoadingIndicator), findsNWidgets(2));
        final stopButton = tester.widget<SecondaryButton>(
          find.ancestor(of: stop, matching: find.byType(SecondaryButton)),
        );
        expect(stopButton.focusNode!.hasFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(LoadingIndicator), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
