import 'dart:convert';
import 'package:flutter/material.dart';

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
      id: 'editorial-tech',
      label: 'Editorial Tech (Space Grotesk + Jakarta)',
      displayFont: 'Space Grotesk',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    TypographyPairing(
      id: 'luxury-serif',
      label: 'Luxury Serif (Cormorant + Jakarta)',
      displayFont: 'Cormorant Garamond',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    TypographyPairing(
      id: 'brutalist-display',
      label: 'Brutalist Display (Syne + IBM Plex Mono)',
      displayFont: 'Syne',
      bodyFont: 'Plus Jakarta Sans',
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
      radiusPx: ((json['radiusPx'] as num?)?.toDouble() ?? 8.0).clamp(0.0, 18.0),
      borderWidthPx:
          ((json['borderWidthPx'] as num?)?.toDouble() ?? 1.0).clamp(1.0, 3.0),
      elevation: ((json['elevation'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 12.0),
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
      final fallbackPreset =
          brightness == Brightness.light ? neoBrutalistInk : obsidianLedger;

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
        texture: texture,
        motion: motion,
      );

  // ─── Curated Starter Presets ──────────────────────────────────────────────

  static const obsidianLedger = ThemeStudioConfig(
    presetId: 'obsidian-editorial',
    name: 'Obsidian Ledger',
    tagline: 'Crisp monochromatic dark editorial with tabular precision',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF09090B),
      surface: Color(0xFF121215),
      surface2: Color(0xFF18181B),
      border: Color(0xFF27272A),
      fg: Color(0xFFFAFAFA),
      muted: Color(0xFFA1A1AA),
      accent: Color(0xFFFFFFFF),
      accentFg: Color(0xFF09090B),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 8, borderWidthPx: 1, elevation: 0),
    typography: TypographyPairing(
      id: 'editorial-tech',
      label: 'Editorial Tech (Space Grotesk + Jakarta)',
      displayFont: 'Space Grotesk',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    texture: 'grid',
    motion: 'orchestrated',
  );

  static const desertGoldLuxury = ThemeStudioConfig(
    presetId: 'desert-gold',
    name: 'Desert Gold Luxury',
    tagline: 'Warm obsidian bronze with burnished gold accents',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF13100D),
      surface: Color(0xFF1C1713),
      surface2: Color(0xFF26201A),
      border: Color(0xFF3A3025),
      fg: Color(0xFFF7F2EA),
      muted: Color(0xFFB5A692),
      accent: Color(0xFFD4AF37),
      accentFg: Color(0xFF13100D),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 0),
    typography: TypographyPairing(
      id: 'luxury-serif',
      label: 'Luxury Serif (Cormorant + Jakarta)',
      displayFont: 'Cormorant Garamond',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    texture: 'grain',
    motion: 'orchestrated',
  );

  static const neoBrutalistInk = ThemeStudioConfig(
    presetId: 'neo-brutalist',
    name: 'Neo-Brutalist Ink',
    tagline: 'Warm paper stock, crisp ink borders, and vermilion punch',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF4F1EA),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFEAE4D7),
      border: Color(0xFF18181B),
      fg: Color(0xFF111111),
      muted: Color(0xFF52525B),
      accent: Color(0xFFFF4D00),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 0, borderWidthPx: 2, elevation: 0),
    typography: TypographyPairing(
      id: 'brutalist-display',
      label: 'Brutalist Display (Syne + IBM Plex Mono)',
      displayFont: 'Syne',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'IBM Plex Mono',
    ),
    texture: 'none',
    motion: 'subtle',
  );

  static const phosphorCrtTerminal = ThemeStudioConfig(
    presetId: 'phosphor-crt',
    name: 'Phosphor CRT Terminal',
    tagline: 'Emerald phosphor glow with scanline atmosphere',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF050A07),
      surface: Color(0xFF0A140E),
      surface2: Color(0xFF102016),
      border: Color(0xFF16402B),
      fg: Color(0xFFE6FFF2),
      muted: Color(0xFF6EE7B7),
      accent: Color(0xFF34D399),
      accentFg: Color(0xFF050A07),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 4, borderWidthPx: 1, elevation: 0),
    typography: TypographyPairing(
      id: 'terminal-mono',
      label: 'Terminal Mono (JetBrains Mono + Space Grotesk)',
      displayFont: 'JetBrains Mono',
      bodyFont: 'Space Grotesk',
      monoFont: 'JetBrains Mono',
    ),
    texture: 'scanlines',
    motion: 'subtle',
  );

  static const editorialAlabaster = ThemeStudioConfig(
    presetId: 'editorial-alabaster',
    name: 'Editorial Alabaster',
    tagline: 'Sunlit archival paper with high-contrast charcoal ink',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFFAF8F5),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFF1EDE6),
      border: Color(0xFFE2DDD3),
      fg: Color(0xFF181614),
      muted: Color(0xFF6B655D),
      accent: Color(0xFF181614),
      accentFg: Color(0xFFFAF8F5),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: TypographyPairing(
      id: 'luxury-serif',
      label: 'Luxury Serif (Cormorant + Jakarta)',
      displayFont: 'Cormorant Garamond',
      bodyFont: 'Plus Jakarta Sans',
      monoFont: 'JetBrains Mono',
    ),
    texture: 'grain',
    motion: 'orchestrated',
  );

  static const List<ThemeStudioConfig> presets = [
    obsidianLedger,
    desertGoldLuxury,
    neoBrutalistInk,
    phosphorCrtTerminal,
    editorialAlabaster,
  ];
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
    required this.texture,
    required this.motion,
  });

  Duration get transitionDuration {
    switch (motion) {
      case 'none':
        return Duration.zero;
      case 'subtle':
        return const Duration(milliseconds: 140);
      default:
        return const Duration(milliseconds: 280);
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
      cardTheme: CardThemeData(color: surface, elevation: 0, shape: shape),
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
      texture: t < 0.5 ? texture : other.texture,
      motion: t < 0.5 ? motion : other.motion,
    );
  }
}

extension ThemeStudioContextExt on BuildContext {
  AppThemeTokens get themeTokens =>
      Theme.of(this).extension<AppThemeTokens>() ??
      ThemeStudioConfig.obsidianLedger.toThemeExtension();
}
