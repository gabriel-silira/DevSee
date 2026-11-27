import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/devsee_tokens.dart';
import 'main_destination.dart';
import 'mobile_shell.dart';
import 'side_navigation.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.destination,
    required this.onDestinationSelected,
    required this.home,
    required this.explore,
    required this.create,
    required this.projects,
    required this.profile,
    required this.onSettings,
    this.secondaryColumn,
  });

  final MainDestination destination;
  final ValueChanged<MainDestination> onDestinationSelected;
  final Widget home;
  final Widget explore;
  final Widget create;
  final Widget projects;
  final Widget profile;
  final VoidCallback onSettings;
  final Widget? secondaryColumn;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  static const _transitionDuration = Duration(milliseconds: 180);

  late final _fade = AnimationController(
    vsync: this,
    duration: _transitionDuration,
    lowerBound: 0.70,
    value: 1,
  );

  @override
  void didUpdateWidget(MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.destination != widget.destination) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _fade.value = 1;
      } else {
        _fade.forward(from: _fade.lowerBound);
      }
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final content = FadeTransition(
      opacity: _fade,
      child: IndexedStack(
        index: widget.destination.index,
        alignment: Alignment.center,
        sizing: StackFit.expand,
        children: [
          for (final destination in MainDestination.values)
            ExcludeFocus(
              excluding: destination != widget.destination,
              child: TickerMode(
                enabled: destination == widget.destination,
                child: switch (destination) {
                  MainDestination.home => widget.home,
                  MainDestination.explore => widget.explore,
                  MainDestination.projects => widget.projects,
                  MainDestination.profile => widget.profile,
                  MainDestination.create
                      when widget.destination == destination =>
                    widget.create,
                  _ => _DestinationPlaceholder(
                    title: destination.label(strings),
                    icon: destination.icon,
                  ),
                },
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final mobile = width < DevSeeLayout.navigationRailMinWidth;
        final desktop = width >= DevSeeLayout.sidebarMinWidth;
        return Scaffold(
          body: SafeArea(
            bottom: !mobile,
            child: Row(
              children: [
                if (!mobile)
                  SideNavigation(
                    expanded: desktop,
                    destination: widget.destination,
                    onDestinationSelected: widget.onDestinationSelected,
                    onSettings: widget.onSettings,
                  ),
                Expanded(
                  key: const ValueKey('main-content'),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: mobile ? 0 : DevSeeLayout.gutter(width),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: SizedBox(
                            width: switch (widget.destination) {
                              MainDestination.explore ||
                              MainDestination.create ||
                              MainDestination.projects =>
                                DevSeeLayout.maxContentWidth,
                              _ => DevSeeLayout.readingWidth,
                            },
                            child: content,
                          ),
                        ),
                        if (desktop && widget.secondaryColumn != null) ...[
                          const SizedBox(width: DevSeeSpace.xl),
                          SizedBox(
                            width: DevSeeLayout.secondaryColumnWidth,
                            child: widget.secondaryColumn,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: mobile
              ? MobileNavigationBar(
                  selectedDestination: widget.destination,
                  onDestinationSelected: widget.onDestinationSelected,
                )
              : null,
        );
      },
    );
  }
}

class _DestinationPlaceholder extends StatelessWidget {
  const _DestinationPlaceholder({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(DevSeeSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: DevSeeShape.panel,
              ),
              child: SizedBox.square(
                dimension: 64,
                child: Icon(icon, size: 30),
              ),
            ),
            const SizedBox(height: DevSeeSpace.lg),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
