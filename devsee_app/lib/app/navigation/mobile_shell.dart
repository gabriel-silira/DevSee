import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/devsee_tokens.dart';
import 'main_destination.dart';

class MobileNavigationBar extends StatelessWidget {
  const MobileNavigationBar({
    super.key,
    required this.selectedDestination,
    required this.onDestinationSelected,
  });

  final MainDestination selectedDestination;
  final ValueChanged<MainDestination> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const Border(top: DevSeeShape.border),
      child: SafeArea(
        top: false,
        child: Semantics(
          role: SemanticsRole.tabBar,
          container: true,
          explicitChildNodes: true,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: DevSeeSpace.xs),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final destination in MainDestination.values)
                        Expanded(
                          child: MergeSemantics(
                            child: _DestinationButton(
                              destination: destination,
                              label: destination.label(strings),
                              selected: destination == selectedDestination,
                              onPressed: () =>
                                  onDestinationSelected(destination),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DestinationButton extends StatelessWidget {
  const _DestinationButton({
    required this.destination,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final MainDestination destination;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isCreate = destination == MainDestination.create;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final labelColor = selected ? colors.primary : colors.onSurfaceVariant;
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      child: TextButton(
        onPressed: onPressed,
        style:
            TextButton.styleFrom(
              foregroundColor: labelColor,
              overlayColor: colors.primary,
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(vertical: DevSeeSpace.sm),
              shape: const RoundedRectangleBorder(
                borderRadius: DevSeeShape.control,
              ),
              animationDuration: duration,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? DevSeeShape.focus
                    : const BorderSide(color: Colors.transparent, width: 2),
              ),
            ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeOut,
              width: 46,
              height: 34,
              decoration: BoxDecoration(
                color: isCreate
                    ? colors.primary
                    : selected
                    ? colors.primary.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: DevSeeShape.control,
              ),
              child: Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: DevSeeIcons.size,
                color: isCreate ? colors.onPrimary : labelColor,
              ),
            ),
            const SizedBox(height: DevSeeSpace.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: labelColor,
                fontSize: 11,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
