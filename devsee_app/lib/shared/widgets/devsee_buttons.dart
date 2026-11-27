import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import 'loading_indicator.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: loading ? null : onPressed,
    focusNode: focusNode,
    child: _ButtonLabel(label: label, loading: loading),
  );
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: loading ? null : onPressed,
    focusNode: focusNode,
    child: _ButtonLabel(label: label, loading: loading),
  );
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({required this.label, required this.loading});

  final String label;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (!loading) return Text(label, textAlign: TextAlign.center);

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: DevSeeSpace.sm,
      runSpacing: DevSeeSpace.xs,
      children: [
        LoadingIndicator(size: DevSeeIcons.small),
        Text(label, textAlign: TextAlign.center),
      ],
    );
  }
}
