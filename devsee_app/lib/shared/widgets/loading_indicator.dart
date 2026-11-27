import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../l10n/generated/app_localizations.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key, this.size = DevSeeIcons.size});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: AppLocalizations.of(context).componentLoading,
    child: ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: MediaQuery.disableAnimationsOf(context)
            ? Icon(
                Icons.hourglass_empty,
                size: size,
                color: Theme.of(context).colorScheme.primary,
              )
            : const CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );
}
