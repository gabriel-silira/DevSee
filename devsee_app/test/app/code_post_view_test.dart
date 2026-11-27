import 'package:devsee_app/app/theme/devsee_theme.dart';
import 'package:devsee_app/app/theme/devsee_tokens.dart';
import 'package:devsee_app/features/home/code_post_view.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('formats, scrolls and copies a snippet without changing it', (
    tester,
  ) async {
    String? clipboard;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboard = (call.arguments as Map<Object?, Object?>)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    final source = List.filled(
      24,
      'final value = "keep this string and the indentation"; // sample',
    ).join('\n');
    await tester.pumpWidget(
      MaterialApp(
        theme: DevSeeTheme.dark,
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: CodePostView(
            code: (filename: 'sample.dart', language: 'dart', source: source),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('sample.dart'), findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    final richText = tester.widget<Text>(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.textSpan?.toPlainText() == source,
      ),
    );
    expect(richText.style?.fontFamily, 'JetBrains Mono');
    final firstToken =
        (richText.textSpan as TextSpan).children!.first as TextSpan;
    expect(firstToken.text, 'final');
    expect(firstToken.style?.color, DevSeeColors.primary);
    final scrollables = tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    );
    final horizontal = scrollables.singleWhere(
      (state) => state.axisDirection == AxisDirection.right,
    );
    final vertical = scrollables.singleWhere(
      (state) => state.axisDirection == AxisDirection.down,
    );
    expect(horizontal.position.maxScrollExtent, greaterThan(0));
    expect(vertical.position.maxScrollExtent, greaterThan(0));
    await tester.drag(find.byType(Scrollbar).first, const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(horizontal.position.pixels, greaterThan(0));
    await tester.drag(find.byType(Scrollbar).first, const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(vertical.position.pixels, greaterThan(0));
    await tester.tap(find.byTooltip('Copiar código'));
    await tester.pumpAndSettle();
    expect(clipboard, source);
    expect(find.text('Código copiado.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
