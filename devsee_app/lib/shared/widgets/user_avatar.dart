import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    required this.initials,
    this.image,
    this.decorative = false,
    this.size = DevSeeSpace.section,
  });

  final String name;
  final String initials;
  final ImageProvider? image;

  /// Use beside a visible name to avoid repeating it to screen readers.
  final bool decorative;
  final double size;

  static String initialsFor(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: decorative ? null : name,
      image: !decorative,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: ClipOval(
            child: ColoredBox(
              color: colors.primary,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(DevSeeSpace.sm),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        initials,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.onPrimary,
                          fontSize: size * .3,
                        ),
                      ),
                    ),
                  ),
                  if (image != null)
                    Image(
                      image: image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) =>
                          const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
