import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

enum MainDestination {
  home('/home', Icons.home_outlined, Icons.home_rounded),
  explore('/explore', Icons.explore_outlined, Icons.explore_rounded),
  create('/create', Icons.add_rounded, Icons.add_rounded),
  projects('/projects', Icons.folder_outlined, Icons.folder_rounded),
  profile('/profile', Icons.person_outline_rounded, Icons.person_rounded);

  const MainDestination(this.path, this.icon, this.selectedIcon);

  final String path;
  final IconData icon;
  final IconData selectedIcon;

  String label(AppLocalizations strings) => switch (this) {
    home => strings.navHome,
    explore => strings.navExplore,
    create => strings.navCreate,
    projects => strings.navProjects,
    profile => strings.navProfile,
  };
}
