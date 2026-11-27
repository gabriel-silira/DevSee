import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../data/models/community_models.dart';
import '../../l10n/generated/app_localizations.dart';

class ProjectCover extends StatelessWidget {
  const ProjectCover({
    super.key,
    required this.project,
    required this.aspectRatio,
    required this.image,
    this.describeImage = false,
  });

  final Project project;
  final double aspectRatio;
  final PostImage? image;
  final bool describeImage;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspectRatio,
    child: switch (image) {
      final image? => ProjectPhoto(image: image, describeImage: describeImage),
      null => _ProjectArtwork(tagIds: project.tagIds),
    },
  );
}

class ProjectPhoto extends StatelessWidget {
  const ProjectPhoto({
    super.key,
    required this.image,
    this.describeImage = true,
  });

  final PostImage image;
  final bool describeImage;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Image.asset(
      image.assetPath,
      fit: BoxFit.cover,
      excludeFromSemantics: !describeImage,
      semanticLabel: switch (image) {
        PostImage.rover => strings.feedRoverImage,
        PostImage.irrigation => strings.feedPumpImage,
      },
    );
  }
}

class _ProjectArtwork extends StatelessWidget {
  const _ProjectArtwork({required this.tagIds});

  final List<String> tagIds;

  @override
  Widget build(BuildContext context) {
    final (icon, tint) = switch (tagIds) {
      _ when tagIds.contains('web') => (
        Icons.map_outlined,
        DevSeeColors.secondary,
      ),
      _ when tagIds.contains('ai') => (Icons.eco_outlined, DevSeeColors.accent),
      _ when tagIds.contains('python') => (
        Icons.insights_rounded,
        DevSeeColors.accent,
      ),
      _ when tagIds.contains('flutter') => (
        Icons.inventory_2_outlined,
        DevSeeColors.primary,
      ),
      _ => (Icons.folder_outlined, DevSeeColors.primary),
    };
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                tint.withValues(alpha: .26),
                DevSeeColors.surface,
              ),
              DevSeeColors.background,
            ],
          ),
        ),
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tint.withValues(alpha: .10),
              border: Border.all(color: tint.withValues(alpha: .38)),
              borderRadius: DevSeeShape.panel,
            ),
            child: Padding(
              padding: const EdgeInsets.all(DevSeeSpace.lg),
              child: Icon(icon, color: tint, size: 34),
            ),
          ),
        ),
      ),
    );
  }
}
