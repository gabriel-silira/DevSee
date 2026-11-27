import 'package:flutter/material.dart';

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../data/models/demo_preferences.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/section_header.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onBack,
    required this.onEditProfile,
  });

  final VoidCallback onBack;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final locale = Localizations.localeOf(context);
    final language = locale.languageCode == 'pt'
        ? DemoLanguage.portugueseBrazil
        : DemoLanguage.english;
    final firstColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SettingsGroup(
          title: strings.settingsAccount,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.profileEdit),
            subtitle: Text('@${repository.currentUser.username}'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onEditProfile,
          ),
        ),
        _SettingsGroup(
          title: strings.settingsAppearance,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.dark_mode_outlined),
            title: Text(strings.settingsDarkTheme),
          ),
        ),
        _SettingsGroup(
          title: strings.feedNotifications,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.settingsBadge),
            subtitle: Text(strings.settingsBadgeBody),
            value: repository.showUnreadBadge,
            onChanged: repository.setShowUnreadBadge,
          ),
        ),
        _SettingsGroup(
          title: strings.settingsLanguage,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.settingsLanguageBody),
              const SizedBox(height: DevSeeSpace.md),
              Wrap(
                spacing: DevSeeSpace.sm,
                runSpacing: DevSeeSpace.xs,
                children: [
                  for (final option in DemoLanguage.values)
                    ChoiceChip(
                      label: Text(switch (option) {
                        DemoLanguage.english => strings.languageEnglish,
                        DemoLanguage.portugueseBrazil =>
                          strings.languagePortugueseBrazil,
                      }),
                      selected: language == option,
                      onSelected: (_) =>
                          repository.setLanguagePreference(option),
                    ),
                ],
              ),
            ],
          ),
        ),
        _SettingsGroup(
          title: strings.settingsAbout,
          child: Text(strings.settingsAboutBody),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: onBack),
        title: Text(strings.navSettings),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(DevSeeSpace.xl),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: DevSeeLayout.maxContentWidth,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final privacy = _PrivacySettings(repository: repository);
                  final wide =
                      DevSeeLayout.isWide(constraints.maxWidth) &&
                      MediaQuery.textScalerOf(context).scale(1) < 1.5;
                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [firstColumn, privacy],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: firstColumn),
                      const SizedBox(width: DevSeeSpace.section),
                      Expanded(child: privacy),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacySettings extends StatelessWidget {
  const _PrivacySettings({required this.repository});

  final DemoRepository repository;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final peers = repository.users
        .where((user) => user.id != repository.currentUser.id)
        .toList(growable: false);
    final blocked = repository.demoBlockedIds;
    return _SettingsGroup(
      title: strings.settingsPrivacy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.settingsPrivacyBody),
          const SizedBox(height: DevSeeSpace.lg),
          Text(
            strings.settingsVisibility,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: DevSeeSpace.sm),
          Wrap(
            spacing: DevSeeSpace.sm,
            runSpacing: DevSeeSpace.xs,
            children: [
              for (final option in DemoProfileVisibility.values)
                ChoiceChip(
                  label: Text(switch (option) {
                    DemoProfileVisibility.everyone => strings.settingsEveryone,
                    DemoProfileVisibility.followers =>
                      strings.settingsFollowers,
                  }),
                  selected: repository.profileVisibility == option,
                  onSelected: (_) => repository.setProfileVisibility(option),
                ),
            ],
          ),
          const SizedBox(height: DevSeeSpace.lg),
          const Divider(),
          ExpansionTile(
            key: const PageStorageKey('demo-block'),
            tilePadding: EdgeInsets.zero,
            title: Text(strings.settingsBlock),
            subtitle: Text(strings.settingsBlockedCount(blocked.length)),
            children: [
              for (final user in peers)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(user.name),
                  value: blocked.contains(user.id),
                  onChanged: (value) =>
                      repository.setDemoBlocked(user.id, value!),
                ),
            ],
          ),
          const Divider(),
          ExpansionTile(
            key: const PageStorageKey('demo-report'),
            tilePadding: EdgeInsets.zero,
            title: Text(strings.settingsReport),
            subtitle: Text(
              strings.settingsReportCount(repository.demoReportCount),
            ),
            maintainState: true,
            children: [_ReportForm(repository: repository)],
          ),
        ],
      ),
    );
  }
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({required this.repository});

  final DemoRepository repository;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _form = GlobalKey<FormState>();
  String? _user;
  DemoReportReason? _reason;
  bool? _recorded;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    String? validateSelection(Object? value) => value == null
        ? AppLocalizations.of(context).manageSelectionRequired
        : null;

    return Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DevSeeSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              itemHeight: null,
              decoration: InputDecoration(
                labelText: strings.settingsProfile,
                errorMaxLines: 3,
              ),
              items: [
                for (final user in widget.repository.users)
                  if (user.id != widget.repository.currentUser.id)
                    DropdownMenuItem(value: user.id, child: Text(user.name)),
              ],
              onChanged: (value) => setState(() {
                _user = value;
                _recorded = null;
              }),
              validator: validateSelection,
            ),
            const SizedBox(height: DevSeeSpace.lg),
            DropdownButtonFormField<DemoReportReason>(
              isExpanded: true,
              itemHeight: null,
              decoration: InputDecoration(
                labelText: strings.settingsReportReason,
                errorMaxLines: 3,
              ),
              items: [
                for (final reason in DemoReportReason.values)
                  DropdownMenuItem(
                    value: reason,
                    child: Text(switch (reason) {
                      DemoReportReason.spam => strings.settingsSpam,
                      DemoReportReason.harassment => strings.settingsHarassment,
                      DemoReportReason.other => strings.settingsOther,
                    }),
                  ),
              ],
              onChanged: (value) => setState(() {
                _reason = value;
                _recorded = null;
              }),
              validator: validateSelection,
            ),
            const SizedBox(height: DevSeeSpace.lg),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PrimaryButton(
                label: strings.settingsRecordReport,
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  final recorded = widget.repository.recordDemoReport(
                    _user!,
                    _reason!,
                  );
                  setState(() => _recorded = recorded);
                },
              ),
            ),
            if (_recorded case final recorded?)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(top: DevSeeSpace.sm),
                  child: Text(
                    recorded
                        ? strings.settingsReportSaved
                        : strings.settingsReportExists,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: DevSeeSpace.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: DevSeeSpace.sm),
        child,
        const SizedBox(height: DevSeeSpace.md),
        const Divider(),
      ],
    ),
  );
}
