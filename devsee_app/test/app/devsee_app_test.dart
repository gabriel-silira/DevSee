import 'package:devsee_app/app/theme/devsee_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/design_preview_app.dart';

void main() {
  testWidgets('preview uses the approved visual theme', (tester) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale(
      'pt',
      'BR',
    );
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const DesignPreviewApp());
    await tester.pumpAndSettle();

    final label = find.text('DevSee visual prototype');
    expect(find.text('Design system'), findsOneWidget);
    expect(label, findsOneWidget);
    final theme = Theme.of(tester.element(label));
    expect(theme.useMaterial3, isTrue);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, DevSeeColors.background);
    expect(theme.colorScheme.surface, DevSeeColors.surface);
    expect(theme.colorScheme.primary, DevSeeColors.primary);
    expect(theme.colorScheme.secondary, DevSeeColors.secondary);
    expect(theme.colorScheme.tertiary, DevSeeColors.accent);
    expect(theme.colorScheme.onSurface, DevSeeColors.primaryText);
    expect(theme.colorScheme.onSurfaceVariant, DevSeeColors.secondaryText);
    expect(theme.textTheme.headlineSmall?.fontFamily, 'Sora');
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
    final sample = tester.widget<Text>(find.text("final brand = 'DevSee';"));
    expect(sample.style?.fontFamily, 'JetBrains Mono');
  });

  testWidgets('renders Brazilian Portuguese on a wide viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const DesignPreviewApp(locale: Locale('pt', 'BR')));
    await tester.pumpAndSettle();

    final label = find.text('Protótipo visual da DevSee');
    expect(label, findsOneWidget);
    expect(find.text('Sistema de design'), findsOneWidget);
    final field = find.byType(TextField);
    expect(field.hitTestable(), findsOneWidget);
    expect(
      tester.widget<TextField>(field).decoration?.labelText,
      'Campo de exemplo',
    );
    expect(
      Localizations.localeOf(tester.element(label)),
      const Locale('pt', 'BR'),
    );
  });

  testWidgets('renders in a narrow viewport with enlarged text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await tester.pumpWidget(const DesignPreviewApp(locale: Locale('pt', 'BR')));
    await tester.pumpAndSettle();

    final label = find.text('Protótipo visual da DevSee');
    expect(label, findsOneWidget);
    await tester.ensureVisible(label);
    await tester.pumpAndSettle();
    final labelRect = tester.getRect(label);
    expect(
      const Rect.fromLTWH(0, 0, 320, 480).contains(labelRect.center),
      isTrue,
      reason: 'The translated label should fit the viewport: $labelRect',
    );
    await tester.ensureVisible(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preview shows the DevSee wordmark', (tester) async {
    await tester.pumpWidget(const DesignPreviewApp());
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('DevSee'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('controls support keyboard focus and clearing a local sample', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const DesignPreviewApp());
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focusedButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Focus field'),
    );
    final theme = Theme.of(tester.element(find.text('Focus field')));
    expect(focusedButton.onPressed, isNotNull);
    expect(
      theme.filledButtonTheme.style?.side?.resolve({
        WidgetState.focused,
      })?.width,
      2,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode?.hasFocus, isTrue);
    await tester.enterText(find.byType(TextField), 'DevSee');
    expect(field.controller?.text, 'DevSee');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Clear field'));
    await tester.pumpAndSettle();

    expect(field.controller?.text, isEmpty);
    final disabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Disabled'),
    );
    expect(disabled.onPressed, isNull);
  });
}
