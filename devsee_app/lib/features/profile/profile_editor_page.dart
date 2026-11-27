import 'package:flutter/material.dart';

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/local/demo_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_text_field.dart';
import '../../shared/widgets/section_header.dart';
import '../explore/explore_labels.dart' show technologyLabel;

class ProfileEditorPage extends StatefulWidget {
  const ProfileEditorPage({super.key, this.userId, required this.onClose});

  final String? userId;
  final VoidCallback onClose;

  @override
  State<ProfileEditorPage> createState() => _ProfileEditorPageState();
}

class _ProfileEditorPageState extends State<ProfileEditorPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _bio;
  late final TextEditingController _github;
  late final TextEditingController _website;
  late final Set<String> _favoriteIds;

  @override
  void initState() {
    super.initState();
    final user = DemoSessionScope.read(context).currentUser;
    _name = TextEditingController(text: user.name);
    _username = TextEditingController(text: user.username);
    _bio = TextEditingController(text: user.bio);
    _github = TextEditingController(text: user.github);
    _website = TextEditingController(text: user.website);
    _favoriteIds = user.favoriteTagIds.toSet();
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    _github.dispose();
    _website.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final mine =
        widget.userId == null || widget.userId == repository.currentUser.id;
    String? validateLink(String? value) =>
        DemoRepository.isValidProfileLink(value ?? '')
        ? null
        : strings.profileInvalidLink;

    void save() {
      final invalid = _form.currentState!.validateGranularly();
      if (invalid.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final first = invalid.first;
          if (first.mounted) {
            Scrollable.ensureVisible(first.context, alignment: .15);
          }
        });
        return;
      }
      repository.updateDemoProfile(
        name: _name.text,
        username: _username.text,
        bio: _bio.text,
        favoriteTagIds: _favoriteIds,
        github: _github.text,
        website: _website.text,
      );
      widget.onClose();
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onClose),
        title: Text(strings.profileEdit),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            DevSeeSpace.lg,
            DevSeeSpace.xl,
            DevSeeSpace.lg,
            DevSeeSpace.section,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: DevSeeLayout.readingWidth,
              ),
              child: !mine
                  ? Text(strings.profileMissingBody)
                  : Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DevSeeTextField(
                            label: strings.profileName,
                            controller: _name,
                            textInputAction: TextInputAction.next,
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? strings.manageFieldRequired
                                : null,
                          ),
                          const SizedBox(height: DevSeeSpace.lg),
                          DevSeeTextField(
                            label: strings.profileUsername,
                            controller: _username,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              final username = value ?? '';
                              if (!DemoRepository.isValidProfileUsername(
                                username,
                              )) {
                                return strings.profileInvalidUsername;
                              }
                              if (!repository.isProfileUsernameAvailable(
                                username,
                              )) {
                                return strings.profileUsernameTaken;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: DevSeeSpace.lg),
                          DevSeeTextField(
                            label: strings.profileBio,
                            controller: _bio,
                            maxLines: 3,
                            textInputAction: TextInputAction.newline,
                          ),
                          const SizedBox(height: DevSeeSpace.xl),
                          SectionHeader(title: strings.profileFavorites),
                          const SizedBox(height: DevSeeSpace.sm),
                          Wrap(
                            spacing: DevSeeSpace.sm,
                            runSpacing: DevSeeSpace.xs,
                            children: [
                              for (final tag in repository.tags)
                                FilterChip(
                                  label: Text(technologyLabel(tag, strings)),
                                  selected: _favoriteIds.contains(tag.id),
                                  onSelected: (selected) => setState(() {
                                    if (selected) {
                                      _favoriteIds.add(tag.id);
                                    } else {
                                      _favoriteIds.remove(tag.id);
                                    }
                                  }),
                                ),
                            ],
                          ),
                          const SizedBox(height: DevSeeSpace.xl),
                          DevSeeTextField(
                            label: strings.profileGitHub,
                            controller: _github,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.next,
                            validator: validateLink,
                          ),
                          const SizedBox(height: DevSeeSpace.lg),
                          DevSeeTextField(
                            label: strings.profileWebsite,
                            controller: _website,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.done,
                            validator: validateLink,
                          ),
                          const SizedBox(height: DevSeeSpace.xxl),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: DevSeeSpace.sm,
                            runSpacing: DevSeeSpace.sm,
                            children: [
                              SecondaryButton(
                                label: MaterialLocalizations.of(context)
                                    .cancelButtonLabel,
                                onPressed: widget.onClose,
                              ),
                              PrimaryButton(
                                label: strings.manageSaveChanges,
                                onPressed: save,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
