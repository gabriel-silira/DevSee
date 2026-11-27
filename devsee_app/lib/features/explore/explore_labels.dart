import 'package:flutter/material.dart';

import '../../app/theme/devsee_tokens.dart';
import '../../data/models/community_models.dart' as model;
import '../../data/models/technology_category.dart';
import '../../l10n/generated/app_localizations.dart';

String technologyLabel(model.TechnologyTag tag, AppLocalizations strings) =>
    switch (tag.id) {
      'ai' => strings.feedAi,
      'robotics' => strings.feedRobotics,
      _ => tag.label,
    };

extension ExploreCategoryLabel on TechnologyCategory {
  IconData get icon => switch (this) {
    TechnologyCategory.web => Icons.language_rounded,
    TechnologyCategory.mobile => Icons.smartphone_rounded,
    TechnologyCategory.ai => Icons.psychology_outlined,
    TechnologyCategory.iot => Icons.memory_rounded,
    TechnologyCategory.robotics => Icons.precision_manufacturing_outlined,
    TechnologyCategory.games => Icons.sports_esports_outlined,
    TechnologyCategory.openSource => Icons.code_rounded,
    TechnologyCategory.design => Icons.design_services_outlined,
  };

  Color get color => switch (this) {
    TechnologyCategory.web ||
    TechnologyCategory.games => DevSeeColors.secondary,
    TechnologyCategory.ai ||
    TechnologyCategory.iot ||
    TechnologyCategory.openSource => DevSeeColors.accent,
    _ => DevSeeColors.primary,
  };

  String label(AppLocalizations strings) => switch (this) {
    TechnologyCategory.web => strings.exploreWeb,
    TechnologyCategory.mobile => strings.exploreMobile,
    TechnologyCategory.ai => strings.exploreAi,
    TechnologyCategory.iot => strings.exploreIoT,
    TechnologyCategory.robotics => strings.exploreRobotics,
    TechnologyCategory.games => strings.exploreGames,
    TechnologyCategory.openSource => strings.exploreOpenSource,
    TechnologyCategory.design => strings.exploreDesign,
  };
}
