import 'package:flutter/material.dart';

import 'devsee_tokens.dart';

abstract final class DevSeeTheme {
  static final dark = _buildDark();

  static ThemeData _buildDark() {
    final colors =
        ColorScheme.fromSeed(
          seedColor: DevSeeColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: DevSeeColors.primary,
          onPrimary: DevSeeColors.background,
          secondary: DevSeeColors.secondary,
          onSecondary: DevSeeColors.background,
          tertiary: DevSeeColors.accent,
          onTertiary: DevSeeColors.background,
          surface: DevSeeColors.surface,
          surfaceContainer: DevSeeColors.surface,
          surfaceTint: Colors.transparent,
          onSurface: DevSeeColors.primaryText,
          onSurfaceVariant: DevSeeColors.secondaryText,
          outline: DevSeeColors.outline,
          outlineVariant: DevSeeColors.divider,
          error: DevSeeColors.error,
          onError: DevSeeColors.background,
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: DevSeeType.bodyFamily,
      scaffoldBackgroundColor: DevSeeColors.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    final text = DevSeeType.apply(base.textTheme);
    const controlShape = RoundedRectangleBorder(
      borderRadius: DevSeeShape.control,
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: DevSeeSpace.lg,
      vertical: DevSeeSpace.md,
    );
    final filledFocusOutline = BorderSide(color: colors.onPrimary, width: 2);
    const errorOutline = BorderSide(color: DevSeeColors.error);

    final filledButton =
        FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: buttonPadding,
          shape: controlShape,
          textStyle: text.labelLarge,
          overlayColor: colors.onPrimary,
          disabledBackgroundColor: DevSeeColors.divider,
          disabledForegroundColor: colors.onSurfaceVariant,
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? filledFocusOutline
                : null,
          ),
        );
    final outlinedButton =
        OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: buttonPadding,
          shape: controlShape,
          textStyle: text.labelLarge,
          foregroundColor: colors.primary,
          disabledForegroundColor: colors.onSurfaceVariant,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return colors.primary.withValues(alpha: 0.07);
            }
            if (states.contains(WidgetState.focused)) {
              return colors.primary.withValues(alpha: 0.06);
            }
            if (states.contains(WidgetState.hovered)) {
              return colors.primary.withValues(alpha: 0.04);
            }
            return null;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return DevSeeShape.border;
            }
            if (states.contains(WidgetState.focused)) return DevSeeShape.focus;
            return DevSeeShape.outline;
          }),
        );

    return base.copyWith(
      textTheme: text,
      focusColor: DevSeeColors.primary.withValues(alpha: 0.20),
      iconTheme: const IconThemeData(
        color: DevSeeColors.secondaryText,
        size: DevSeeIcons.size,
      ),
      iconButtonTheme: IconButtonThemeData(
        style:
            IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: DevSeeColors.primaryText,
              shape: controlShape,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? DevSeeShape.focus
                    : null,
              ),
            ),
      ),
      dividerTheme: const DividerThemeData(
        color: DevSeeColors.divider,
        thickness: 1,
        space: 1,
      ),
      cardTheme: const CardThemeData(
        color: DevSeeColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: DevSeeShape.panel,
          side: DevSeeShape.border,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: filledButton),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlinedButton),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: DevSeeShape.panel,
          side: DevSeeShape.border,
        ),
        constraints: const BoxConstraints(maxWidth: 560),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        modalBackgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: DevSeeShape.panelRadius),
          side: DevSeeShape.border,
        ),
        constraints: const BoxConstraints(maxWidth: 640),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: DevSeeColors.surface,
        hoverColor: colors.primary.withValues(alpha: 0.08),
        constraints: const BoxConstraints(minHeight: 48),
        contentPadding: buttonPadding,
        hintStyle: text.bodyLarge?.copyWith(color: DevSeeColors.secondaryText),
        labelStyle: text.bodyLarge?.copyWith(color: DevSeeColors.secondaryText),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => text.bodyLarge!.copyWith(
            color: states.contains(WidgetState.error)
                ? DevSeeColors.error
                : states.contains(WidgetState.focused)
                ? DevSeeColors.primary
                : DevSeeColors.secondaryText,
          ),
        ),
        border: _inputBorder(DevSeeShape.outline),
        enabledBorder: _inputBorder(DevSeeShape.outline),
        disabledBorder: _inputBorder(DevSeeShape.border),
        focusedBorder: _inputBorder(DevSeeShape.focus),
        errorBorder: _inputBorder(errorOutline),
        focusedErrorBorder: _inputBorder(errorOutline.copyWith(width: 2)),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: DevSeeColors.primary,
        selectionColor: DevSeeColors.primary.withValues(alpha: 0.35),
        selectionHandleColor: DevSeeColors.primary,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(BorderSide side) =>
      OutlineInputBorder(borderRadius: DevSeeShape.control, borderSide: side);
}
