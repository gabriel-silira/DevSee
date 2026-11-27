import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import 'section_header.dart';

Future<T?> showDevSeeDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showDialog<T>(context: context, builder: builder);

class DevSeeDialog extends StatelessWidget {
  const DevSeeDialog({
    super.key,
    required this.title,
    required this.child,
    required this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: SectionHeader(title: title),
    content: child,
    actions: actions,
    scrollable: true,
    insetPadding: const EdgeInsets.all(DevSeeSpace.lg),
  );
}

Future<T?> showDevSeeBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  builder: builder,
  isScrollControlled: true,
  useSafeArea: true,
  requestFocus: true,
);

class DevSeeBottomSheet extends StatelessWidget {
  const DevSeeBottomSheet({
    super.key,
    required this.title,
    required this.child,
    required this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DevSeeSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(namesRoute: true, child: SectionHeader(title: title)),
            const SizedBox(height: DevSeeSpace.md),
            child,
            const SizedBox(height: DevSeeSpace.xl),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: DevSeeSpace.sm,
              overflowSpacing: DevSeeSpace.sm,
              children: actions,
            ),
          ],
        ),
      ),
    ),
  );
}
