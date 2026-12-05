import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme_studio_presets.dart';

class TypographyPairing {
  final String id;
  final String label;
  final String displayFont;
  final String bodyFont;
  final String monoFont;

  const TypographyPairing({
    required this.id,
    required this.label,
    required this.displayFont,
    required this.bodyFont,
    required this.monoFont,
  });

  static const List<TypographyPairing> curated = [
    TypographyPairing(
      id: 'debtfree-classic',
      label: 'Life OS Classic (Plus Jakarta Sans + JetBrains Mono)',
      displayFont: 'Plus Jakarta Sans',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    TypographyPairing(
      id: 'editorial-tech',
      label: 'Editorial Tech (Space Grotesk + Jakarta)',
      displayFont: 'Space Grotesk',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    TypographyPairing(
      id: 'luxury-serif',
      label: 'Luxury Serif (Cormorant Garamond + Jakarta)',
      displayFont: 'Cormorant Garamond',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    TypographyPairing(
      id: 'brutalist-display',
      label: 'Brutalist Display (Syne + IBM Plex Mono)',
      displayFont: 'Syne',
      bodyFont: 'IBM Plex Mono',
      monoFont: 'IBM Plex Mono',
    ),
    TypographyPairing(
      id: 'terminal-mono',
      label: 'Terminal Mono (JetBrains Mono + Space Grotesk)',
      displayFont: 'JetBrains Mono',
      bodyFont: 'Space Grotesk',
      monoFont: 'JetBrains Mono',
    ),
  ];

  static TextStyle _safeGoogleFont(
    String family, {
    TextStyle? base,
    FontWeight? fontWeight,
    double? fontSize,
    Color? color,
  }) {
    try {
      return GoogleFonts.getFont(
        family,
        textStyle: base,
        fontWeight: fontWeight,
        fontSize: fontSize,
        color: color,
      );
    } catch (_) {
      return (base ?? const TextStyle()).copyWith(
        fontFamily: family,
        fontWeight: fontWeight,
        fontSize: fontSize,
        color: color,
      );
    }
  }

  TextTheme buildTextTheme(TextTheme base) {
    final body = _safeGoogleFont(bodyFont, base: base.bodyMedium);
    final display = _safeGoogleFont(displayFont, base: base.headlineMedium);

    return base.copyWith(
      displayLarge: display.copyWith(fontSize: base.displayLarge?.fontSize, fontWeight: FontWeight.w700),
      displayMedium: display.copyWith(fontSize: base.displayMedium?.fontSize, fontWeight: FontWeight.w700),
      displaySmall: display.copyWith(fontSize: base.displaySmall?.fontSize, fontWeight: FontWeight.w700),
      headlineLarge: display.copyWith(fontSize: base.headlineLarge?.fontSize, fontWeight: FontWeight.w700),
      headlineMedium: display.copyWith(fontSize: base.headlineMedium?.fontSize, fontWeight: FontWeight.w700),
      headlineSmall: display.copyWith(fontSize: base.headlineSmall?.fontSize, fontWeight: FontWeight.w700),
      titleLarge: display.copyWith(fontSize: base.titleLarge?.fontSize, fontWeight: FontWeight.w700),
      titleMedium: body.copyWith(fontSize: base.titleMedium?.fontSize, fontWeight: FontWeight.w600),
      titleSmall: body.copyWith(fontSize: base.titleSmall?.fontSize, fontWeight: FontWeight.w600),
      bodyLarge: body.copyWith(fontSize: base.bodyLarge?.fontSize),
      bodyMedium: body.copyWith(fontSize: base.bodyMedium?.fontSize),
      bodySmall: body.copyWith(fontSize: base.bodySmall?.fontSize),
      labelLarge: body.copyWith(fontSize: base.labelLarge?.fontSize, fontWeight: FontWeight.w600),
      labelMedium: body.copyWith(fontSize: base.labelMedium?.fontSize, fontWeight: FontWeight.w600),
      labelSmall: body.copyWith(fontSize: base.labelSmall?.fontSize),
    );
  }
}

class ThemeStudioColors {
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color border;
  final Color fg;
  final Color muted;
  final Color accent;
  final Color accentFg;

  const ThemeStudioColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.fg,
    required this.muted,
    required this.accent,
    required this.accentFg,
  });

  ThemeStudioColors copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? border,
    Color? fg,
    Color? muted,
    Color? accent,
    Color? accentFg,
  }) {
    return ThemeStudioColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      border: border ?? this.border,
      fg: fg ?? this.fg,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentFg: accentFg ?? this.accentFg,
    );
  }

  Map<String, dynamic> toJson() => {
        'bg': colorToHex(bg),
        'surface': colorToHex(surface),
        'surface2': colorToHex(surface2),
        'border': colorToHex(border),
        'fg': colorToHex(fg),
        'muted': colorToHex(muted),
        'accent': colorToHex(accent),
        'accentFg': colorToHex(accentFg),
      };

  factory ThemeStudioColors.fromJson(
    Map<String, dynamic> json,
    ThemeStudioColors fallback,
  ) {
    return ThemeStudioColors(
      bg: hexToColor(json['bg'] as String?) ?? fallback.bg,
      surface: hexToColor(json['surface'] as String?) ?? fallback.surface,
      surface2: hexToColor(json['surface2'] as String?) ?? fallback.surface2,
      border: hexToColor(json['border'] as String?) ?? fallback.border,
      fg: hexToColor(json['fg'] as String?) ?? fallback.fg,
      muted: hexToColor(json['muted'] as String?) ?? fallback.muted,
      accent: hexToColor(json['accent'] as String?) ?? fallback.accent,
      accentFg: hexToColor(json['accentFg'] as String?) ?? fallback.accentFg,
    );
  }

  static String colorToHex(Color c) {
    final argb = c.toARGB32();
    return '#${(argb & 0x00FFFFFF).toRadixString(16).padLeft(6, '0')}';
  }

  static Color? hexToColor(String? raw) {
    if (raw == null) return null;
    var hex = raw.trim().replaceFirst('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    } else if (hex.length != 8) {
      return null;
    }
    final parsed = int.tryParse(hex, radix: 16);
    if (parsed == null) return null;
    return Color(parsed);
  }
}

class ThemeStudioGeometry {
  final double radiusPx;
  final double borderWidthPx;
  final double elevation;

  const ThemeStudioGeometry({
    required this.radiusPx,
    required this.borderWidthPx,
    required this.elevation,
  });

  ThemeStudioGeometry copyWith({
    double? radiusPx,
    double? borderWidthPx,
    double? elevation,
  }) {
    return ThemeStudioGeometry(
      radiusPx: radiusPx ?? this.radiusPx,
      borderWidthPx: borderWidthPx ?? this.borderWidthPx,
      elevation: elevation ?? this.elevation,
    );
  }

  Map<String, dynamic> toJson() => {
        'radiusPx': radiusPx,
        'borderWidthPx': borderWidthPx,
        'elevation': elevation,
      };

  factory ThemeStudioGeometry.fromJson(Map<String, dynamic> json) {
    return ThemeStudioGeometry(
      radiusPx: ((json['radiusPx'] as num?)?.toDouble() ?? 8.0).clamp(0.0, 24.0),
      borderWidthPx:
          ((json['borderWidthPx'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 3.0),
      elevation: ((json['elevation'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 8.0),
    );
  }
}

class ThemeStudioConfig {
  final String presetId;
  final String name;
  final String tagline;
  final Brightness brightness;
  final ThemeStudioColors colors;
  final ThemeStudioGeometry geometry;
  final TypographyPairing typography;
  final String texture; // 'none' | 'grid' | 'grain' | 'scanlines'
  final String motion; // 'orchestrated' | 'subtle' | 'none'

  const ThemeStudioConfig({
    required this.presetId,
    required this.name,
    required this.tagline,
    required this.brightness,
    required this.colors,
    required this.geometry,
    required this.typography,
    required this.texture,
    required this.motion,
  });

  ThemeStudioConfig copyWith({
    String? presetId,
    String? name,
    String? tagline,
    Brightness? brightness,
    ThemeStudioColors? colors,
    ThemeStudioGeometry? geometry,
    TypographyPairing? typography,
    String? texture,
    String? motion,
  }) {
    return ThemeStudioConfig(
      presetId: presetId ?? this.presetId,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      brightness: brightness ?? this.brightness,
      colors: colors ?? this.colors,
      geometry: geometry ?? this.geometry,
      typography: typography ?? this.typography,
      texture: texture ?? this.texture,
      motion: motion ?? this.motion,
    );
  }

  /// Adapts surface/foreground tokens cleanly when the user toggles Light/Dark mode
  /// while preserving the active preset's accent and geometry.
  ThemeStudioConfig adaptToBrightness(Brightness target) {
    if (brightness == target) return this;

    if (presetId == 'debtfree-default') {
      if (target == Brightness.dark) {
        return copyWith(
          brightness: Brightness.dark,
          colors: const ThemeStudioColors(
            bg: Color(0xFF0F172A),
            surface: Color(0xFF1E293B),
            surface2: Color(0xFF334155),
            border: Color(0xFF475569),
            fg: Color(0xFFF8FAFC),
            muted: Color(0xFF94A3B8),
            accent: Color(0xFF6366F1),
            accentFg: Color(0xFFFFFFFF),
          ),
        );
      }
      return ThemeStudioPresets.lifeOsDefault;
    }

    // If a curated preset is being switched back to its native brightness, restore exact colors.
    final nativePreset = ThemeStudioPresets.all
        .where((p) => p.presetId == presetId && p.brightness == target)
        .firstOrNull;
    if (nativePreset != null) {
      return nativePreset.copyWith(
        geometry: geometry,
        typography: typography,
        texture: texture,
        motion: motion,
      );
    }

    // Otherwise preserve the preset's accent and adapt surfaces & ink for contrast.
    final preservedAccent = colors.accent;
    final accentLuminance = preservedAccent.computeLuminance();
    final safeAccent = (target == Brightness.light && accentLuminance > 0.78)
        ? const Color(0xFF18181B)
        : (target == Brightness.dark && accentLuminance < 0.08)
            ? const Color(0xFFFAFAFA)
            : preservedAccent;
    final safeAccentFg =
        safeAccent.computeLuminance() > 0.5 ? const Color(0xFF09090B) : Colors.white;

    final adaptedColors = target == Brightness.dark
        ? ThemeStudioColors(
            bg: const Color(0xFF09090B),
            surface: const Color(0xFF121215),
            surface2: const Color(0xFF18181B),
            border: const Color(0xFF27272A),
            fg: const Color(0xFFFAFAFA),
            muted: const Color(0xFFA1A1AA),
            accent: safeAccent,
            accentFg: safeAccentFg,
          )
        : ThemeStudioColors(
            bg: const Color(0xFFF8FAFC),
            surface: const Color(0xFFFFFFFF),
            surface2: const Color(0xFFF1F5F9),
            border: const Color(0xFFE2E8F0),
            fg: const Color(0xFF0F172A),
            muted: const Color(0xFF64748B),
            accent: safeAccent,
            accentFg: safeAccentFg,
          );

    return copyWith(
      brightness: target,
      colors: adaptedColors,
    );
  }

  Map<String, dynamic> toJson() => {
        'presetId': presetId,
        'name': name,
        'tagline': tagline,
        'brightness': brightness == Brightness.light ? 'light' : 'dark',
        'colors': colors.toJson(),
        'geometry': geometry.toJson(),
        'typography': {
          'pairingId': typography.id,
          'displayFont': typography.displayFont,
          'bodyFont': typography.bodyFont,
          'monoFont': typography.monoFont,
        },
        'atmosphere': {
          'texture': texture,
          'motion': motion,
        },
      };

  String toPrettyJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  static ThemeStudioConfig? tryFromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(decoded);
      final brightnessStr = (map['brightness'] as String? ?? 'dark').toLowerCase();
      final brightness =
          brightnessStr == 'light' ? Brightness.light : Brightness.dark;
      final fallbackPreset = brightness == Brightness.light
          ? ThemeStudioPresets.lifeOsDefault
          : ThemeStudioPresets.obsidianLedger;

      final colorsMap = map['colors'] is Map
          ? Map<String, dynamic>.from(map['colors'] as Map)
          : <String, dynamic>{};
      final geoMap = map['geometry'] is Map
          ? Map<String, dynamic>.from(map['geometry'] as Map)
          : <String, dynamic>{};
      final typoMap = map['typography'] is Map
          ? Map<String, dynamic>.from(map['typography'] as Map)
          : <String, dynamic>{};
      final atmoMap = map['atmosphere'] is Map
          ? Map<String, dynamic>.from(map['atmosphere'] as Map)
          : <String, dynamic>{};

      final pairingId = typoMap['pairingId'] as String? ?? 'editorial-tech';
      final pairing = TypographyPairing.curated.firstWhere(
        (p) => p.id == pairingId,
        orElse: () => TypographyPairing(
          id: pairingId,
          label: typoMap['displayFont'] as String? ?? 'Custom Pairing',
          displayFont: typoMap['displayFont'] as String? ?? 'Space Grotesk',
          bodyFont: typoMap['bodyFont'] as String? ?? 'Plus Jakarta Sans',
          monoFont: typoMap['monoFont'] as String? ?? 'JetBrains Mono',
        ),
      );

      final texture = (atmoMap['texture'] as String? ?? 'none').toLowerCase();
      final validTexture =
          const ['none', 'grid', 'grain', 'scanlines'].contains(texture)
              ? texture
              : 'none';
      final motion = (atmoMap['motion'] as String? ?? 'orchestrated').toLowerCase();
      final validMotion =
          const ['orchestrated', 'subtle', 'none'].contains(motion)
              ? motion
              : 'orchestrated';

      return ThemeStudioConfig(
        presetId: map['presetId'] as String? ?? 'custom',
        name: map['name'] as String? ?? 'Imported Theme',
        tagline: map['tagline'] as String? ?? 'Custom imported theme tokens',
        brightness: brightness,
        colors: ThemeStudioColors.fromJson(colorsMap, fallbackPreset.colors),
        geometry: ThemeStudioGeometry.fromJson(geoMap),
        typography: pairing,
        texture: validTexture,
        motion: validMotion,
      );
    } catch (_) {
      return null;
    }
  }

  AppThemeTokens toThemeExtension() => AppThemeTokens(
        bg: colors.bg,
        surface: colors.surface,
        surface2: colors.surface2,
        border: colors.border,
        fg: colors.fg,
        muted: colors.muted,
        accent: colors.accent,
        accentFg: colors.accentFg,
        radius: geometry.radiusPx,
        borderWidth: geometry.borderWidthPx,
        elevation: geometry.elevation,
        displayFont: typography.displayFont,
        bodyFont: typography.bodyFont,
        monoFont: typography.monoFont,
        texture: texture,
        motion: motion,
      );

  static ThemeStudioConfig get obsidianLedger => ThemeStudioPresets.obsidianLedger;
  static ThemeStudioConfig get desertGoldLuxury => ThemeStudioPresets.desertGoldLuxury;
  static ThemeStudioConfig get neoBrutalistInk => ThemeStudioPresets.neoBrutalistInk;
  static ThemeStudioConfig get phosphorCrtTerminal => ThemeStudioPresets.phosphorCrtTerminal;
  static ThemeStudioConfig get editorialAlabaster => ThemeStudioPresets.editorialAlabaster;
  static List<ThemeStudioConfig> get presets => ThemeStudioPresets.all;
}

class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color border;
  final Color fg;
  final Color muted;
  final Color accent;
  final Color accentFg;
  final double radius;
  final double borderWidth;
  final double elevation;
  final String displayFont;
  final String bodyFont;
  final String monoFont;
  final String texture; // 'none' | 'grid' | 'grain' | 'scanlines'
  final String motion; // 'orchestrated' | 'subtle' | 'none'

  const AppThemeTokens({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.fg,
    required this.muted,
    required this.accent,
    required this.accentFg,
    required this.radius,
    required this.borderWidth,
    this.elevation = 0,
    this.displayFont = 'Space Grotesk',
    this.bodyFont = 'Plus Jakarta Sans',
    this.monoFont = 'JetBrains Mono',
    required this.texture,
    required this.motion,
  });

  bool get isDarkSurface => bg.computeLuminance() < 0.5;
  Color get successColor => isDarkSurface ? const Color(0xFF34D399) : const Color(0xFF059669);
  Color get dangerColor => isDarkSurface ? const Color(0xFFF87171) : const Color(0xFFDC2626);
  Color get warningColor => isDarkSurface ? const Color(0xFFFBBF24) : const Color(0xFFD97706);

  Duration get motionDuration {
    switch (motion) {
      case 'none':
        return Duration.zero;
      case 'subtle':
        return const Duration(milliseconds: 140);
      default:
        return const Duration(milliseconds: 260);
    }
  }

  ThemeData toMaterialTheme({
    required Brightness brightness,
    required TextTheme textTheme,
  }) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: border, width: borderWidth),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: fg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: surface2,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? accent : muted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? fg : muted,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(color: border, thickness: borderWidth),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface2,
        contentTextStyle: TextStyle(color: fg),
      ),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accent,
        onPrimary: accentFg,
        secondary: surface2,
        onSecondary: fg,
        surface: surface,
        onSurface: fg,
        error: const Color(0xFFEF4444),
        onError: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: elevation,
        shape: shape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: border, width: borderWidth),
        ),
      ),
      textTheme: textTheme.apply(bodyColor: fg, displayColor: fg),
      extensions: [this],
    );
  }

  @override
  AppThemeTokens copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? border,
    Color? fg,
    Color? muted,
    Color? accent,
    Color? accentFg,
    double? radius,
    double? borderWidth,
    double? elevation,
    String? displayFont,
    String? bodyFont,
    String? monoFont,
    String? texture,
    String? motion,
  }) =>
      AppThemeTokens(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        surface2: surface2 ?? this.surface2,
        border: border ?? this.border,
        fg: fg ?? this.fg,
        muted: muted ?? this.muted,
        accent: accent ?? this.accent,
        accentFg: accentFg ?? this.accentFg,
        radius: radius ?? this.radius,
        borderWidth: borderWidth ?? this.borderWidth,
        elevation: elevation ?? this.elevation,
        displayFont: displayFont ?? this.displayFont,
        bodyFont: bodyFont ?? this.bodyFont,
        monoFont: monoFont ?? this.monoFont,
        texture: texture ?? this.texture,
        motion: motion ?? this.motion,
      );

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) return this;
    return AppThemeTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      border: Color.lerp(border, other.border, t)!,
      fg: Color.lerp(fg, other.fg, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentFg: Color.lerp(accentFg, other.accentFg, t)!,
      radius: radius + (other.radius - radius) * t,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
      elevation: elevation + (other.elevation - elevation) * t,
      displayFont: t < 0.5 ? displayFont : other.displayFont,
      bodyFont: t < 0.5 ? bodyFont : other.bodyFont,
      monoFont: t < 0.5 ? monoFont : other.monoFont,
      texture: t < 0.5 ? texture : other.texture,
      motion: t < 0.5 ? motion : other.motion,
    );
  }
}

/// Static bridge for accessing active Theme Studio tokens where no BuildContext is available.
class ThemeStudioBridge {
  ThemeStudioBridge._();

  static AppThemeTokens tokens =
      ThemeStudioPresets.obsidianLedger.toThemeExtension();
  static bool isDefaultPreset = false;

  static void sync(AppThemeTokens next, {required bool isDefault}) {
    tokens = next;
    isDefaultPreset = isDefault;
  }
}

extension ThemeStudioContextExt on BuildContext {
  AppThemeTokens get themeTokens =>
      Theme.of(this).extension<AppThemeTokens>() ?? ThemeStudioBridge.tokens;
}
