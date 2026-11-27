import 'package:flutter/material.dart';

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/models/community_models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_card.dart';
import '../../shared/widgets/devsee_text_field.dart';
import '../../shared/widgets/section_header.dart';
import '../explore/explore_labels.dart' show technologyLabel;
import '../home/feed_post_card.dart';

enum _CodeLanguage { dart, python, cpp }

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({
    super.key,
    required this.onCancel,
    required this.onPublished,
  });

  final VoidCallback onCancel;
  final ValueChanged<String> onPublished;

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _form = GlobalKey<FormState>();
  final _body = TextEditingController();
  final _title = TextEditingController();
  final _filename = TextEditingController();
  final _source = TextEditingController();
  final _tagIds = <String>{};
  PostKind _kind = PostKind.moment;
  _CodeLanguage? _language;
  String? _projectId;
  PostImage? _image;
  bool _published = false;

  String? get _topic =>
      _kind == PostKind.discussion && _title.text.trim().isNotEmpty
      ? _title.text.trim()
      : null;
  String? get _project => _kind == PostKind.projectUpdate ? _projectId : null;
  PostImage? get _attachment => _kind == PostKind.moment ? _image : null;

  CodeSnippet? get _snippet {
    if (_kind != PostKind.code ||
        _language == null ||
        _filename.text.trim().isEmpty ||
        _source.text.trim().isEmpty) {
      return null;
    }
    return (
      filename: _filename.text.trim(),
      language: _language!.name,
      source: _source.text,
    );
  }

  @override
  void dispose() {
    _body.dispose();
    _title.dispose();
    _filename.dispose();
    _source.dispose();
    super.dispose();
  }

  void _refreshPreview(String _) => setState(() {});

  void _publish() {
    if (_published) return;
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      final field = invalid.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (field.mounted) Scrollable.ensureVisible(field.context);
      });
      return;
    }

    final repository = DemoSessionScope.read(context);
    final post = repository.publishPost(
      kind: _kind,
      body: _body.text,
      title: _topic,
      projectId: _project,
      tagIds: _tagIds,
      code: _snippet,
      image: _attachment,
    );
    _published = true;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).composePublished)),
      );
    widget.onPublished(post.id);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final repository = DemoSessionScope.watch(context);
    String? requiredText(String? value) =>
        value == null || value.trim().isEmpty ? strings.composeRequired : null;
    final bodyLabel = switch (_kind) {
      PostKind.moment => strings.composeMomentBody,
      PostKind.code => strings.composeCodeBody,
      PostKind.projectUpdate => strings.composeUpdateBody,
      PostKind.discussion => strings.composeDiscussionBody,
    };
    final draft = Post(
      id: 'compose-preview',
      authorId: repository.currentUser.id,
      body: _body.text.trim(),
      title: _topic,
      kind: _kind,
      createdAt: DateTime.now(),
      projectId: _project,
      code: _snippet,
      image: _attachment,
      tagIds: _tagIds,
    );
    final hasPreview =
        draft.body.isNotEmpty ||
        draft.title != null ||
        draft.code != null ||
        draft.image != null ||
        draft.projectId != null ||
        draft.tagIds.isNotEmpty;

    final form = Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DevSeeSpace.md,
        children: [
          SectionHeader(
            title: strings.composeType,
            style: theme.textTheme.titleMedium,
          ),
          Wrap(
            spacing: DevSeeSpace.sm,
            runSpacing: DevSeeSpace.xs,
            children: [
              for (final kind in PostKind.values)
                ChoiceChip(
                  label: Text(_kindLabel(kind, strings)),
                  selected: kind == _kind,
                  onSelected: (_) {
                    if (_kind == kind) return;
                    _form.currentState?.clearError();
                    setState(() => _kind = kind);
                  },
                ),
            ],
          ),
          if (_kind == PostKind.discussion)
            DevSeeTextField(
              key: const ValueKey('compose-topic'),
              controller: _title,
              label: strings.composeDiscussionTitle,
              validator: requiredText,
              onChanged: _refreshPreview,
              textInputAction: TextInputAction.next,
            ),
          if (_kind == PostKind.projectUpdate)
            DropdownButtonFormField<String>(
              initialValue: _projectId,
              isExpanded: true,
              itemHeight: null,
              decoration: InputDecoration(labelText: strings.composeProject),
              items: [
                for (final project in repository.projects())
                  DropdownMenuItem(
                    value: project.id,
                    child: Text(project.title),
                  ),
              ],
              onChanged: (project) => setState(() => _projectId = project),
              validator: (value) =>
                  value == null ? strings.composeSelectProject : null,
            ),
          DevSeeTextField(
            key: const ValueKey('compose-body'),
            controller: _body,
            label: bodyLabel,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            validator: requiredText,
            onChanged: _refreshPreview,
          ),
          if (_kind == PostKind.code) ...[
            DropdownButtonFormField<_CodeLanguage>(
              initialValue: _language,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings.composeLanguage),
              items: const [
                DropdownMenuItem(
                  value: _CodeLanguage.dart,
                  child: Text('Dart'),
                ),
                DropdownMenuItem(
                  value: _CodeLanguage.python,
                  child: Text('Python'),
                ),
                DropdownMenuItem(value: _CodeLanguage.cpp, child: Text('C++')),
              ],
              onChanged: (language) => setState(() => _language = language),
              validator: (value) =>
                  value == null ? strings.composeSelectLanguage : null,
            ),
            DevSeeTextField(
              key: const ValueKey('compose-filename'),
              controller: _filename,
              label: strings.composeFilename,
              sensitive: true,
              validator: requiredText,
              onChanged: _refreshPreview,
              textInputAction: TextInputAction.next,
            ),
            DevSeeTextField(
              key: const ValueKey('compose-source'),
              controller: _source,
              label: strings.composeSource,
              maxLines: 6,
              sensitive: true,
              keyboardType: TextInputType.multiline,
              style: DevSeeType.code.copyWith(
                color: theme.colorScheme.onSurface,
              ),
              validator: requiredText,
              onChanged: _refreshPreview,
            ),
          ],
          if (_kind == PostKind.moment)
            DropdownButtonFormField<PostImage>(
              initialValue: _image,
              isExpanded: true,
              itemHeight: null,
              decoration: InputDecoration(labelText: strings.composeImage),
              items: [
                DropdownMenuItem(child: Text(strings.composeNoImage)),
                DropdownMenuItem(
                  value: PostImage.rover,
                  child: Text(strings.composeRover),
                ),
                DropdownMenuItem(
                  value: PostImage.irrigation,
                  child: Text(strings.composeIrrigation),
                ),
              ],
              onChanged: (image) => setState(() => _image = image),
            ),
          SectionHeader(
            title: strings.composeTags,
            style: theme.textTheme.titleMedium,
          ),
          Wrap(
            spacing: DevSeeSpace.sm,
            runSpacing: DevSeeSpace.xs,
            children: [
              for (final tag in repository.tags)
                FilterChip(
                  label: Text(technologyLabel(tag, strings)),
                  selected: _tagIds.contains(tag.id),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _tagIds.add(tag.id);
                    } else {
                      _tagIds.remove(tag.id);
                    }
                  }),
                ),
            ],
          ),
        ],
      ),
    );

    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DevSeeSpace.md,
      children: [
        SectionHeader(title: strings.composePreview),
        if (hasPreview)
          FeedPostCard(
            key: const ValueKey('compose-preview-card'),
            post: draft,
            repository: repository,
            preview: true,
          )
        else
          DevSeeCard(
            child: Text(
              strings.composePreviewEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );

    return SingleChildScrollView(
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        DevSeeSpace.lg,
        DevSeeSpace.xl,
        DevSeeSpace.lg,
        DevSeeSpace.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DevSeeSpace.xl,
        children: [
          SectionHeader(
            title: strings.composeTitle,
            style: theme.textTheme.displaySmall,
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide =
                  constraints.maxWidth >= 880 &&
                  MediaQuery.textScalerOf(context).scale(1) < 1.5;
              return wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: form),
                        const SizedBox(width: DevSeeSpace.xxl),
                        Expanded(flex: 5, child: preview),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: DevSeeSpace.xl,
                      children: [form, preview],
                    );
            },
          ),
          Wrap(
            spacing: DevSeeSpace.md,
            runSpacing: DevSeeSpace.sm,
            children: [
              PrimaryButton(label: strings.composePublish, onPressed: _publish),
              SecondaryButton(
                label: MaterialLocalizations.of(context).cancelButtonLabel,
                onPressed: widget.onCancel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _kindLabel(PostKind kind, AppLocalizations strings) => switch (kind) {
  PostKind.moment => strings.composeMoment,
  PostKind.code => strings.composeCode,
  PostKind.projectUpdate => strings.composeProjectUpdate,
  PostKind.discussion => strings.composeDiscussion,
};
