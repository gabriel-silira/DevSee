import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/devsee_wordmark.dart';
import '../theme/devsee_tokens.dart';
import 'main_destination.dart';

class SideNavigation extends StatelessWidget {
  const SideNavigation({
    super.key,
    required this.expanded,
    required this.destination,
    required this.onDestinationSelected,
    required this.onSettings,
  });

  final bool expanded;
  final MainDestination destination;
  final ValueChanged<MainDestination> onDestinationSelected;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final inset = expanded ? DevSeeSpace.lg : DevSeeSpace.sm;
    return SizedBox(
      width: expanded ? 248 : 80,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        shape: const BorderDirectional(end: DevSeeShape.border),
        child: CustomScrollView(
          primary: false,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: inset,
                vertical: DevSeeSpace.xl,
              ),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: expanded
                          ? AlignmentDirectional.centerStart
                          : Alignment.center,
                      child: DevSeeWordmark(fontSize: expanded ? 34 : 18),
                    ),
                    const SizedBox(height: DevSeeSpace.xxl),
                    Semantics(
                      role: SemanticsRole.tabBar,
                      container: true,
                      explicitChildNodes: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: DevSeeSpace.sm,
                        children: [
                          for (final item in MainDestination.values)
                            _SideButton(
                              item: item,
                              expanded: expanded,
                              label: item.label(strings),
                              selected: item == destination,
                              onPressed: () => onDestinationSelected(item),
                            ),
                        ],
                      ),
                    ),
                    if (expanded) ...[
                      const Spacer(),
                      const SizedBox(height: DevSeeSpace.xl),
                      const Divider(),
                      const SizedBox(height: DevSeeSpace.lg),
                      Row(
                        children: [
                          const Icon(Icons.account_circle_outlined),
                          const SizedBox(width: DevSeeSpace.md),
                          Expanded(child: Text(strings.navDemoProfile)),
                          IconButton(
                            tooltip: strings.navSettings,
                            onPressed: onSettings,
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({
    required this.item,
    required this.expanded,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final MainDestination item;
  final bool expanded;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final create = item == MainDestination.create;
    final foreground = create
        ? colors.onPrimary
        : selected
        ? colors.primary
        : colors.onSurfaceVariant;
    final icon = Icon(
      selected ? item.selectedIcon : item.icon,
      color: foreground,
    );
    final button = TextButton(
      onPressed: onPressed,
      style:
          TextButton.styleFrom(
            foregroundColor: foreground,
            backgroundColor: create
                ? colors.primary
                : selected
                ? colors.primary.withValues(alpha: .14)
                : Colors.transparent,
            overlayColor: foreground,
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? DevSeeSpace.lg : DevSeeSpace.xs,
              vertical: DevSeeSpace.sm,
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: DevSeeShape.control,
            ),
          ).copyWith(
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.focused)) {
                return create
                    ? DevSeeShape.focus.copyWith(color: colors.onPrimary)
                    : DevSeeShape.focus;
              }
              if (create && selected) {
                return BorderSide(color: colors.onPrimary, width: 1);
              }
              return const BorderSide(color: Colors.transparent, width: 2);
            }),
          ),
      child: expanded
          ? Row(
              children: [
                icon,
                const SizedBox(width: DevSeeSpace.md),
                Flexible(child: ExcludeSemantics(child: Text(label))),
              ],
            )
          : icon,
    );
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        label: label,
        child: expanded
            ? button
            : Tooltip(
                message: label,
                excludeFromSemantics: true,
                child: button,
              ),
      ),
    );
  }
}
