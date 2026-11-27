import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import '../../shared/widgets/devsee_text_field.dart';
import '../../shared/widgets/devsee_wordmark.dart';
import '../../shared/widgets/section_header.dart';
import 'component_examples.dart';

class DesignSystemPreview extends StatelessWidget {
  const DesignSystemPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final type = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: DevSeeLayout.gutter(width),
                vertical: DevSeeSpace.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: DevSeeLayout.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: DevSeeWordmark(),
                      ),
                      const SizedBox(height: DevSeeSpace.xl),
                      SectionHeader(
                        title: strings.designSystemTitle,
                        style: DevSeeLayout.isWide(width)
                            ? type.displayLarge
                            : type.displaySmall,
                      ),
                      const SizedBox(height: DevSeeSpace.sm),
                      Text(
                        strings.prototypeLabel,
                        style: type.bodyLarge?.copyWith(
                          color: DevSeeColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: DevSeeSpace.xl),
                      const Divider(),
                      const SizedBox(height: DevSeeSpace.xl),
                      if (DevSeeLayout.isWide(width))
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _Foundations()),
                            SizedBox(width: DevSeeSpace.xxl),
                            Expanded(flex: 2, child: _Controls()),
                          ],
                        )
                      else
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Foundations(),
                            SizedBox(height: DevSeeSpace.xxl),
                            _Controls(),
                          ],
                        ),
                      const SizedBox(height: DevSeeSpace.section),
                      const Divider(),
                      const SizedBox(height: DevSeeSpace.xl),
                      const ComponentExamples(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Foundations extends StatelessWidget {
  const _Foundations();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: strings.designPalette),
        const SizedBox(height: DevSeeSpace.md),
        Wrap(
          spacing: DevSeeSpace.sm,
          runSpacing: DevSeeSpace.md,
          children: [
            _Swatch(strings.colorBackground, DevSeeColors.background),
            _Swatch(strings.colorSurface, DevSeeColors.surface),
            _Swatch(strings.colorPrimary, DevSeeColors.primary),
            _Swatch(strings.colorAccent, DevSeeColors.accent),
            _Swatch(strings.colorSecondary, DevSeeColors.secondary),
            _Swatch(strings.colorPrimaryText, DevSeeColors.primaryText),
            _Swatch(strings.colorSecondaryText, DevSeeColors.secondaryText),
          ],
        ),
        const SizedBox(height: DevSeeSpace.xxl),
        SectionHeader(title: strings.designTypography),
        const SizedBox(height: DevSeeSpace.md),
        Text('Sora', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: DevSeeSpace.xs),
        Text(
          strings.designInterSample,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: DevSeeColors.secondaryText),
        ),
        const SizedBox(height: DevSeeSpace.md),
        DecoratedBox(
          decoration: const BoxDecoration(
            gradient: DevSeeEffects.surfaceGradient,
            borderRadius: DevSeeShape.control,
            border: Border.fromBorderSide(DevSeeShape.border),
          ),
          child: const Padding(
            padding: EdgeInsets.all(DevSeeSpace.lg),
            child: Text("final brand = 'DevSee';", style: DevSeeType.code),
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final hex = color.toARGB32().toRadixString(16).substring(2).toUpperCase();
    return SizedBox(
      width: 128,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: DevSeeShape.control,
              border: const Border.fromBorderSide(DevSeeShape.border),
            ),
            child: const SizedBox(width: double.infinity, height: 32),
          ),
          const SizedBox(height: DevSeeSpace.xs),
          Text(label, style: type.bodySmall),
          Text(
            '#$hex',
            style: DevSeeType.code.copyWith(
              color: DevSeeColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatefulWidget {
  const _Controls();

  @override
  State<_Controls> createState() => _ControlsState();
}

class _ControlsState extends State<_Controls> {
  final _controller = TextEditingController();
  final _fieldFocus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _fieldFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: strings.designControls),
        const SizedBox(height: DevSeeSpace.md),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: DevSeeColors.surface,
            borderRadius: DevSeeShape.panel,
            boxShadow: DevSeeEffects.shadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: DevSeeEffects.brandGradient,
                  borderRadius: BorderRadius.vertical(
                    top: DevSeeShape.panelRadius,
                  ),
                ),
                child: SizedBox(height: DevSeeSpace.xs),
              ),
              Padding(
                padding: const EdgeInsets.all(DevSeeSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: DevSeeSpace.sm,
                      runSpacing: DevSeeSpace.sm,
                      children: [
                        PrimaryButton(
                          onPressed: _fieldFocus.requestFocus,
                          label: strings.designFocusField,
                        ),
                        SecondaryButton(
                          onPressed: _controller.clear,
                          label: strings.designClearField,
                        ),
                        PrimaryButton(
                          onPressed: null,
                          label: strings.designDisabled,
                        ),
                      ],
                    ),
                    const SizedBox(height: DevSeeSpace.lg),
                    DevSeeTextField(
                      controller: _controller,
                      focusNode: _fieldFocus,
                      label: strings.designSampleField,
                      hint: strings.designFieldHint,
                      prefixIcon: Icons.edit_outlined,
                      suffix: IconButton(
                        tooltip: strings.designClearField,
                        icon: const Icon(Icons.close),
                        onPressed: _controller.clear,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
