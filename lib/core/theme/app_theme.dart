import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../features/theme_studio/models/theme_studio_tokens.dart';

class AppTheme {
  static ShadThemeData fromStudio(ThemeStudioConfig config) {
    final c = config.colors;
    final isDark = config.brightness == Brightness.dark;
    final baseScheme = isDark
        ? const ShadZincColorScheme.dark()
        : const ShadZincColorScheme.light();

    final scheme = baseScheme.copyWith(
      background: c.bg,
      foreground: c.fg,
      card: c.surface,
      cardForeground: c.fg,
      popover: c.surface2,
      popoverForeground: c.fg,
      primary: c.accent,
      primaryForeground: c.accentFg,
      secondary: c.surface2,
      secondaryForeground: c.fg,
      muted: c.surface2,
      mutedForeground: c.muted,
      accent: c.surface2,
      accentForeground: c.fg,
      border: c.border,
      input: c.border,
      ring: c.accent,
    );

    return ShadThemeData(
      brightness: config.brightness,
      colorScheme: scheme,
      radius: BorderRadius.circular(config.geometry.radiusPx),
    );
  }

  static ThemeData materialFromStudio(ThemeStudioConfig config) {
    final base = config.brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true).textTheme
        : ThemeData.light(useMaterial3: true).textTheme;
    final pairedTextTheme = config.typography.buildTextTheme(base);
    return config.toThemeExtension().toMaterialTheme(
          brightness: config.brightness,
          textTheme: pairedTextTheme,
        );
  }

  static ShadThemeData lightTheme() {
    return fromStudio(ThemeStudioConfig.editorialAlabaster);
  }

  static ShadThemeData darkTheme() {
    return fromStudio(ThemeStudioConfig.obsidianLedger);
  }
}
