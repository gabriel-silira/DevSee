import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_card.dart';
import '../../shared/widgets/devsee_labels.dart';
import '../../shared/widgets/devsee_overlays.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/user_avatar.dart';

class ComponentExamples extends StatefulWidget {
  const ComponentExamples({super.key});

  @override
  State<ComponentExamples> createState() => _ComponentExamplesState();
}

class _ComponentExamplesState extends State<ComponentExamples> {
  final _startFocus = FocusNode();
  final _stopFocus = FocusNode();
  bool _loading = false;

  void _toggleLoading() {
    setState(() => _loading = !_loading);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) (_loading ? _stopFocus : _startFocus).requestFocus();
    });
  }

  @override
  void dispose() {
    _startFocus.dispose();
    _stopFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: strings.componentExamples),
        const SizedBox(height: DevSeeSpace.lg),
        DevSeeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: DevSeeSpace.md,
                runSpacing: DevSeeSpace.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const UserAvatar(
                    name: 'Marina Costa',
                    initials: 'MC',
                    decorative: true,
                  ),
                  Text(
                    'Marina Costa',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: DevSeeSpace.md),
              Wrap(
                spacing: DevSeeSpace.sm,
                runSpacing: DevSeeSpace.sm,
                children: [
                  const TechnologyTag(label: 'Flutter'),
                  const TechnologyTag(label: 'Dart'),
                  StatusBadge(
                    label: strings.componentInProgress,
                    tone: StatusTone.active,
                  ),
                ],
              ),
              const SizedBox(height: DevSeeSpace.lg),
              Wrap(
                spacing: DevSeeSpace.sm,
                runSpacing: DevSeeSpace.sm,
                children: [
                  PrimaryButton(
                    label: strings.componentOpenDialog,
                    onPressed: () => _openDialog(context),
                  ),
                  SecondaryButton(
                    label: strings.componentOpenSheet,
                    onPressed: () => _openSheet(context),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: DevSeeSpace.xxl),
        EmptyState(
          title: strings.componentEmptyTitle,
          description: strings.componentEmptyDescription,
        ),
        const SizedBox(height: DevSeeSpace.xxl),
        SectionHeader(title: strings.componentProgressTitle),
        const SizedBox(height: DevSeeSpace.md),
        Wrap(
          spacing: DevSeeSpace.sm,
          runSpacing: DevSeeSpace.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PrimaryButton(
              label: strings.componentStartLoading,
              onPressed: _toggleLoading,
              loading: _loading,
              focusNode: _startFocus,
            ),
            SecondaryButton(
              label: strings.componentStopLoading,
              onPressed: _loading ? _toggleLoading : null,
              focusNode: _stopFocus,
            ),
            if (_loading) const ExcludeSemantics(child: LoadingIndicator()),
          ],
        ),
      ],
    );
  }

  void _openDialog(BuildContext context) {
    showDevSeeDialog<void>(
      context: context,
      builder: (context) {
        final strings = AppLocalizations.of(context);
        return DevSeeDialog(
          title: strings.componentDialogTitle,
          actions: [
            PrimaryButton(
              label: strings.componentClose,
              onPressed: () => Navigator.pop(context),
            ),
          ],
          child: Text(strings.componentDialogBody),
        );
      },
    );
  }

  void _openSheet(BuildContext context) {
    showDevSeeBottomSheet<void>(
      context: context,
      builder: (context) {
        final strings = AppLocalizations.of(context);
        return DevSeeBottomSheet(
          title: strings.componentSheetTitle,
          actions: [
            SecondaryButton(
              label: strings.componentClose,
              onPressed: () => Navigator.pop(context),
            ),
          ],
          child: Text(strings.componentSheetBody),
        );
      },
    );
  }
}
