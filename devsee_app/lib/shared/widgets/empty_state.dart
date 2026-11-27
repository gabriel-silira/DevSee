import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import 'section_header.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String description;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
      const SizedBox(height: DevSeeSpace.md),
      SectionHeader(title: title),
      const SizedBox(height: DevSeeSpace.xs),
      Text(
        description,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      if (action != null) ...[const SizedBox(height: DevSeeSpace.lg), action!],
    ],
  );
}
