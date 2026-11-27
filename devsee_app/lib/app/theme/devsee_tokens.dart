import 'package:flutter/material.dart';

abstract final class DevSeeColors {
  static const background = Color(0xFF0D1020);
  static const surface = Color(0xFF1B2035);
  static const primary = Color(0xFFA277FF);
  static const accent = Color(0xFF58DFB2);
  static const secondary = Color(0xFF568DFF);
  static const primaryText = Color(0xFFF5F6FF);
  static const secondaryText = Color(0xFFA8AEC6);

  static const divider = Color(0xFF353B54);
  static const outline = Color(0xFF696F8C);
  static const error = Color(0xFFFFADB6);
}

abstract final class DevSeeType {
  static const headingFamily = 'Sora';
  static const bodyFamily = 'Inter';
  static const codeFamily = 'JetBrains Mono';

  static const code = TextStyle(
    fontFamily: codeFamily,
    fontSize: 14,
    height: 1.55,
    color: DevSeeColors.accent,
  );

  static TextTheme apply(TextTheme base) {
    final body = base.apply(
      fontFamily: bodyFamily,
      bodyColor: DevSeeColors.primaryText,
      displayColor: DevSeeColors.primaryText,
    );
    return body.copyWith(
      displayLarge: _heading(48),
      displayMedium: _heading(40),
      displaySmall: _heading(32),
      headlineLarge: _heading(28),
      headlineMedium: _heading(24),
      headlineSmall: _heading(20),
      titleLarge: _heading(18),
      titleMedium: _heading(16),
      titleSmall: _heading(14),
      bodyLarge: body.bodyLarge?.copyWith(height: 1.5, letterSpacing: 0),
      bodyMedium: body.bodyMedium?.copyWith(height: 1.5, letterSpacing: 0),
      bodySmall: body.bodySmall?.copyWith(height: 1.5, letterSpacing: 0),
      labelLarge: body.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation.weight(600)],
      ),
    );
  }

  static TextStyle _heading(double size) => TextStyle(
    fontFamily: headingFamily,
    fontSize: size,
    fontWeight: FontWeight.w600,
    fontVariations: const [FontVariation.weight(600)],
    height: 1.2,
    letterSpacing: -size * 0.025,
    color: DevSeeColors.primaryText,
  );
}

abstract final class DevSeeSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const section = 48.0;
}

abstract final class DevSeeShape {
  static const control = BorderRadius.all(Radius.circular(12));
  static const panelRadius = Radius.circular(16);
  static const panel = BorderRadius.all(panelRadius);
  static const border = BorderSide(color: DevSeeColors.divider);
  static const outline = BorderSide(color: DevSeeColors.outline);
  static const focus = BorderSide(color: DevSeeColors.primary, width: 2);
}

abstract final class DevSeeEffects {
  // Lettering colors from the official horizontal DevSee signature.
  static const wordmarkGradient = LinearGradient(
    colors: [Color(0xFF9240FF), Color(0xFF15B9FF), Color(0xFF00F2C8)],
  );

  static const surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [DevSeeColors.surface, DevSeeColors.background],
  );

  static const brandGradient = LinearGradient(
    colors: [DevSeeColors.primary, DevSeeColors.secondary],
  );

  static const shadow = [
    BoxShadow(color: Color(0x40000000), offset: Offset(0, 6), blurRadius: 18),
  ];
}

abstract final class DevSeeIcons {
  static const size = 24.0;
  static const small = 18.0;
}

abstract final class DevSeeLayout {
  static const navigationRailMinWidth = 600.0;
  static const sidebarMinWidth = 1024.0;
  static const readingWidth = 720.0;
  static const secondaryColumnWidth = 256.0;
  static const wide = 760.0;
  static const maxContentWidth = 1120.0;

  static bool isWide(double width) => width >= wide;

  static double gutter(double width) =>
      isWide(width) ? DevSeeSpace.xxl : DevSeeSpace.lg;
}
