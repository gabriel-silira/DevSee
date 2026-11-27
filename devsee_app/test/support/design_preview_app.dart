import 'package:devsee_app/app/theme/devsee_theme.dart';
import 'package:devsee_app/features/design_preview/design_system_preview.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

class DesignPreviewApp extends StatelessWidget {
  const DesignPreviewApp({super.key, this.locale = const Locale('en')});

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: DevSeeTheme.dark,
      home: const DesignSystemPreview(),
    );
  }
}
