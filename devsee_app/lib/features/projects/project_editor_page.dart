import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/demo_session_scope.dart';
import '../../app/theme/devsee_tokens.dart';
import '../../data/models/community_models.dart' as model;
import '../../data/models/technology_category.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/devsee_text_field.dart';
import '../explore/explore_labels.dart';
import 'project_cover.dart';

class ProjectEditorPage extends StatefulWidget {
  const ProjectEditorPage({
    super.key,
    this.projectId,
    required this.onCancel,
    required this.onSaved,
  });

  final String? projectId;
  final VoidCallback onCancel;
  final ValueChanged<String> onSaved;

  @override
  State<ProjectEditorPage> createState() => _ProjectEditorPageState();
}

class _ProjectEditorPageState extends State<ProjectEditorPage> {
  final _form = GlobalKey<FormState>();
  final _technologies = GlobalKey<FormFieldState<Set<String>>>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  TechnologyCategory? _category;
  model.ProjectStatus? _status;
  model.PostImage? _cover;

  @override
  void initState() {
    super.initState();
    final id = widget.projectId;
    final project = id == null
        ? null
        : DemoSessionScope.read(context).projectById(id);
    _name = TextEditingController(text: project?.title);
    _description = TextEditingController(
      text: project?.description ?? project?.summary,
    );
    _category = project?.category;
    _status = project?.status;
    _cover = project?.cover;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    final id = widget.projectId;
    final title = id == null
        ? strings.projectsCreate
        : strings.manageEditProject;
    if (id != null && !repository.canEditProject(id)) {
      return _EditorScaffold(
        title: title,
        onCancel: widget.onCancel,
        child: Text(strings.manageProjectUnavailable),
      );
    }
    final initialTags = repository.projectById(id ?? '')?.tagIds.toSet();
    return _EditorScaffold(
      title: title,
      onCancel: widget.onCancel,
      child: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RequiredField(label: strings.manageProjectName, controller: _name),
            const SizedBox(height: DevSeeSpace.lg),
            _RequiredField(
              label: strings.manageDescription,
              controller: _description,
              maxLines: 4,
            ),
            const SizedBox(height: DevSeeSpace.xl),
            _EditorSelect(
              label: strings.manageCategory,
              value: _category,
              options: TechnologyCategory.values,
              labelFor: (category) => category.label(strings),
              onChanged: (category) => _category = category,
            ),
            const SizedBox(height: DevSeeSpace.lg),
            _EditorSelect(
              label: strings.manageStatus,
              value: _status,
              options: model.ProjectStatus.values,
              labelFor: (status) => projectStatusLabel(status, strings),
              onChanged: (status) => _status = status,
            ),
            const SizedBox(height: DevSeeSpace.xl),
            FormField<Set<String>>(
              key: _technologies,
              initialValue: initialTags ?? const {},
              validator: (tags) => tags == null || tags.isEmpty
                  ? strings.manageTechnologiesRequired
                  : null,
              builder: (field) {
                final selected = field.value!;
                return _ChoiceGroup(
                  title: strings.manageTechnologies,
                  errorText: field.errorText,
                  children: [
                    for (final tag in repository.tags)
                      FilterChip(
                        label: Text(technologyLabel(tag, strings)),
                        selected: selected.contains(tag.id),
                        onSelected: (include) {
                          final updated = {...selected};
                          if (include) {
                            updated.add(tag.id);
                          } else {
                            updated.remove(tag.id);
                          }
                          field.didChange(updated);
                        },
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: DevSeeSpace.xl),
            _ChoiceGroup(
              title: strings.manageCover,
              children: [
                for (final image in [null, ...model.PostImage.values])
                  ChoiceChip(
                    label: Text(switch (image) {
                      null => strings.manageNoCover,
                      model.PostImage.rover => strings.composeRover,
                      model.PostImage.irrigation => strings.composeIrrigation,
                    }),
                    selected: _cover == image,
                    onSelected: (_) => setState(() => _cover = image),
                  ),
              ],
            ),
            if (_cover case final image?) ...[
              const SizedBox(height: DevSeeSpace.md),
              ClipRRect(
                borderRadius: DevSeeShape.panel,
                child: AspectRatio(
                  aspectRatio: 2.5,
                  child: ProjectPhoto(image: image),
                ),
              ),
            ],
            _EditorActions(
              label: id == null
                  ? strings.projectsCreate
                  : strings.manageSaveChanges,
              onCancel: widget.onCancel,
              onSave: () {
                if (!_validateEditor(_form)) return;
                final project = repository.saveProject(
                  projectId: id,
                  title: _name.text,
                  description: _description.text,
                  category: _category!,
                  tagIds: _technologies.currentState!.value!,
                  status: _status!,
                  cover: _cover,
                );
                widget.onSaved(project.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class DevLogEditorPage extends StatefulWidget {
  const DevLogEditorPage({
    super.key,
    required this.projectId,
    required this.onCancel,
    required this.onSaved,
  });

  final String projectId;
  final VoidCallback onCancel;
  final VoidCallback onSaved;

  @override
  State<DevLogEditorPage> createState() => _DevLogEditorPageState();
}

class _DevLogEditorPageState extends State<DevLogEditorPage> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  model.DevLogStage? _stage;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final repository = DemoSessionScope.watch(context);
    return _EditorScaffold(
      title: strings.manageAddDevLog,
      onCancel: widget.onCancel,
      child: !repository.canAddDevLog(widget.projectId)
          ? Text(strings.manageProjectUnavailable)
          : Form(
              key: _form,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RequiredField(
                    label: strings.manageUpdateTitle,
                    controller: _title,
                  ),
                  const SizedBox(height: DevSeeSpace.lg),
                  _RequiredField(
                    label: strings.manageDescription,
                    controller: _description,
                    maxLines: 4,
                  ),
                  const SizedBox(height: DevSeeSpace.xl),
                  _EditorSelect(
                    label: strings.manageProgressStatus,
                    value: _stage,
                    options: model.DevLogStage.values,
                    labelFor: (stage) => devLogStageLabel(stage, strings),
                    onChanged: (stage) => _stage = stage,
                  ),
                  const SizedBox(height: DevSeeSpace.lg),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        '${strings.manageDate} · ${DateFormat.yMMMd(strings.localeName).format(_date)}',
                      ),
                    ),
                  ),
                  _EditorActions(
                    label: strings.manageSaveDevLog,
                    onCancel: widget.onCancel,
                    onSave: () {
                      if (!_validateEditor(_form)) return;
                      repository.addDevLog(
                        projectId: widget.projectId,
                        title: _title.text,
                        body: _description.text,
                        date: _date,
                        stage: _stage!,
                      );
                      widget.onSaved();
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

bool _validateEditor(GlobalKey<FormState> form) {
  final invalid = form.currentState!.validateGranularly();
  if (invalid.isEmpty) return true;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final first = invalid.first;
    if (first.mounted) Scrollable.ensureVisible(first.context, alignment: .15);
  });
  return false;
}

class _EditorScaffold extends StatelessWidget {
  const _EditorScaffold({
    required this.title,
    required this.onCancel,
    required this.child,
  });

  final String title;
  final VoidCallback onCancel;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(onPressed: onCancel),
      title: Text(title),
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
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _RequiredField extends StatelessWidget {
  const _RequiredField({
    required this.label,
    required this.controller,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final int maxLines;

  @override
  Widget build(BuildContext context) => DevSeeTextField(
    label: label,
    controller: controller,
    maxLines: maxLines,
    textInputAction: maxLines == 1
        ? TextInputAction.next
        : TextInputAction.newline,
    validator: (value) => value == null || value.trim().isEmpty
        ? AppLocalizations.of(context).manageFieldRequired
        : null,
  );
}

class _EditorSelect<T> extends StatelessWidget {
  const _EditorSelect({
    required this.label,
    required this.value,
    required this.options,
    required this.labelFor,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<T> options;
  final String Function(T) labelFor;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    initialValue: value,
    isExpanded: true,
    itemHeight: null,
    decoration: InputDecoration(labelText: label, errorMaxLines: 3),
    items: [
      for (final option in options)
        DropdownMenuItem(value: option, child: Text(labelFor(option))),
    ],
    onChanged: onChanged,
    validator: (value) => value == null
        ? AppLocalizations.of(context).manageSelectionRequired
        : null,
  );
}

class _ChoiceGroup extends StatelessWidget {
  const _ChoiceGroup({
    required this.title,
    required this.children,
    this.errorText,
  });

  final String title;
  final List<Widget> children;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: DevSeeSpace.sm),
        Wrap(
          spacing: DevSeeSpace.sm,
          runSpacing: DevSeeSpace.xs,
          children: children,
        ),
        if (errorText case final error?)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }
}

class _EditorActions extends StatelessWidget {
  const _EditorActions({
    required this.label,
    required this.onCancel,
    required this.onSave,
  });

  final String label;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: DevSeeSpace.xxl),
    child: Wrap(
      alignment: WrapAlignment.end,
      spacing: DevSeeSpace.sm,
      runSpacing: DevSeeSpace.sm,
      children: [
        SecondaryButton(
          label: MaterialLocalizations.of(context).cancelButtonLabel,
          onPressed: onCancel,
        ),
        PrimaryButton(label: label, onPressed: onSave),
      ],
    ),
  );
}
