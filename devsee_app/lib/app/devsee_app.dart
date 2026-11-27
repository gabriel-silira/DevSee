import 'package:flutter/material.dart';

import '../data/local/demo_repository.dart';
import '../data/models/demo_preferences.dart';
import '../l10n/generated/app_localizations.dart';
import 'demo_session_scope.dart';
import 'navigation/main_router.dart';
import 'theme/devsee_theme.dart';

class DevSeeApp extends StatefulWidget {
  const DevSeeApp({super.key, this.locale = const Locale('en')});

  final Locale locale;

  @override
  State<DevSeeApp> createState() => _DevSeeAppState();
}

class _DevSeeAppState extends State<DevSeeApp> {
  final _router = MainRouter();
  final _repository = DemoRepository();
  DemoLanguage? _language;

  @override
  void initState() {
    super.initState();
    _repository.addListener(_syncLanguage);
  }

  void _syncLanguage() {
    final preference = _repository.languagePreference;
    if (_language != preference) setState(() => _language = preference);
  }

  @override
  void dispose() {
    _router.dispose();
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoSessionScope(
      repository: _repository,
      child: MaterialApp.router(
        title: 'DevSee',
        locale: switch (_language) {
          DemoLanguage.english => const Locale('en'),
          DemoLanguage.portugueseBrazil => const Locale('pt', 'BR'),
          null => widget.locale,
        },
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: const [Locale('en'), Locale('pt', 'BR')],
        theme: DevSeeTheme.dark,
        routerConfig: _router.config,
      ),
    );
  }
}
