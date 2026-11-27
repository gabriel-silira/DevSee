import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_buttons.dart';
import 'onboarding_art.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _index = 0;

  void _move(int offset) {
    final target = _index + offset;
    if (target < 0 || target >= OnboardingScene.values.length) return;
    setState(() => _index = target);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scene = OnboardingScene.values[_index];
    final count = OnboardingScene.values.length;
    final isLast = _index == count - 1;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 210);
    final (title, description) = switch (scene) {
      OnboardingScene.discover => (
        strings.onboardingDiscoverTitle,
        strings.onboardingDiscoverBody,
      ),
      OnboardingScene.share => (
        strings.onboardingShareTitle,
        strings.onboardingShareBody,
      ),
      OnboardingScene.build => (
        strings.onboardingBuildTitle,
        strings.onboardingBuildBody,
      ),
    };

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = DevSeeLayout.isWide(constraints.maxWidth);
            final gutter = DevSeeLayout.gutter(constraints.maxWidth);
            final artwork = OnboardingArt(scene: scene);
            final copy = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: wide
                        ? theme.textTheme.displayLarge
                        : theme.textTheme.displaySmall,
                  ),
                ),
                const SizedBox(height: DevSeeSpace.lg),
                Text(
                  description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                    maxWidth: 1024,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(gutter),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_index > 0)
                              IconButton(
                                tooltip: MaterialLocalizations.of(context)
                                    .backButtonTooltip,
                                onPressed: () => _move(-1),
                                icon: const BackButtonIcon(),
                              )
                            else
                              const SizedBox.shrink(),
                            Flexible(
                              child: SecondaryButton(
                                label: strings.onboardingSkip,
                                onPressed: widget.onFinished,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: DevSeeSpace.xxl,
                          ),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onHorizontalDragEnd: (details) {
                              final velocity = details.primaryVelocity ?? 0;
                              if (velocity.abs() >= 100) {
                                _move(velocity < 0 ? 1 : -1);
                              }
                            },
                            child: AnimatedSwitcher(
                              duration: duration,
                              layoutBuilder: (current, previous) => Stack(
                                alignment: Alignment.center,
                                children: [
                                  for (final child in previous)
                                    IgnorePointer(
                                      child: ExcludeSemantics(child: child),
                                    ),
                                  ?current,
                                ],
                              ),
                              child: wide
                                  ? Row(
                                      key: ValueKey((scene, wide)),
                                      children: [
                                        Expanded(child: copy),
                                        const SizedBox(
                                          width: DevSeeSpace.section,
                                        ),
                                        Expanded(child: artwork),
                                      ],
                                    )
                                  : Column(
                                      key: ValueKey((scene, wide)),
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        artwork,
                                        const SizedBox(height: DevSeeSpace.xxl),
                                        copy,
                                      ],
                                    ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Semantics(
                                  liveRegion: true,
                                  label: strings.onboardingProgress(
                                    _index + 1,
                                    count,
                                  ),
                                  child: Row(
                                    children: [
                                      for (var i = 0; i < count; i++)
                                        AnimatedContainer(
                                          duration: duration,
                                          margin:
                                              const EdgeInsetsDirectional.only(
                                                end: DevSeeSpace.sm,
                                              ),
                                          width: i == _index ? 28 : 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: i == _index
                                                ? scene.accent
                                                : DevSeeColors.outline,
                                            borderRadius: DevSeeShape.control,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: DevSeeSpace.lg),
                                PrimaryButton(
                                  label: isLast
                                      ? strings.onboardingStart
                                      : strings.onboardingNext,
                                  onPressed: isLast
                                      ? widget.onFinished
                                      : () => _move(1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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
