import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';

class DevSeeCard extends StatelessWidget {
  const DevSeeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(DevSeeSpace.lg),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: padding, child: child),
  );
}
