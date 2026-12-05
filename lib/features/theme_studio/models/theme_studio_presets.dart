import 'package:flutter/material.dart';
import 'theme_studio_tokens.dart';

/// All 30 curated Theme Studio presets matching `references/presets.json`.
class ThemeStudioPresets {
  ThemeStudioPresets._();

  static const _classic = TypographyPairing(
    id: 'debtfree-classic',
    label: 'Life OS Classic (Plus Jakarta Sans + JetBrains Mono)',
    displayFont: 'Plus Jakarta Sans',
    bodyFont: 'Plus Jakarta Sans',
    monoFont: 'JetBrains Mono',
  );

  static const _editorialTech = TypographyPairing(
    id: 'editorial-tech',
    label: 'Editorial Tech (Space Grotesk + Jakarta)',
    displayFont: 'Space Grotesk',
    bodyFont: 'Plus Jakarta Sans',
    monoFont: 'JetBrains Mono',
  );

  static const _luxurySerif = TypographyPairing(
    id: 'luxury-serif',
    label: 'Luxury Serif (Cormorant Garamond + Jakarta)',
    displayFont: 'Cormorant Garamond',
    bodyFont: 'Plus Jakarta Sans',
    monoFont: 'JetBrains Mono',
  );

  static const _brutalist = TypographyPairing(
    id: 'brutalist-display',
    label: 'Brutalist Display (Syne + IBM Plex Mono)',
    displayFont: 'Syne',
    bodyFont: 'IBM Plex Mono',
    monoFont: 'IBM Plex Mono',
  );

  static const _terminalMono = TypographyPairing(
    id: 'terminal-mono',
    label: 'Terminal Mono (JetBrains Mono + Space Grotesk)',
    displayFont: 'JetBrains Mono',
    bodyFont: 'Space Grotesk',
    monoFont: 'JetBrains Mono',
  );

  static const lifeOsDefault = ThemeStudioConfig(
    presetId: 'debtfree-default',
    name: 'Life OS Default',
    tagline: 'Original Indigo & Slate (follows Light/Dark mode)',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF8FAFC),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFF1F5F9),
      border: Color(0xFFE2E8F0),
      fg: Color(0xFF0F172A),
      muted: Color(0xFF64748B),
      accent: Color(0xFF4F46E5),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 14, borderWidthPx: 1, elevation: 0),
    typography: _classic,
    texture: 'none',
    motion: 'orchestrated',
  );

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
    typography: _editorialTech,
    texture: 'grid',
    motion: 'orchestrated',
  );

  static const desertGoldLuxury = ThemeStudioConfig(
    presetId: 'desert-gold',
    name: 'Desert Gold Luxury',
    tagline: 'Warm obsidian espresso with brushed gold accents & editorial grain',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF13100D),
      surface: Color(0xFF1C1713),
      surface2: Color(0xFF26201A),
      border: Color(0xFF382F26),
      fg: Color(0xFFFAF5EE),
      muted: Color(0xFFB5A898),
      accent: Color(0xFFD4AF37),
      accentFg: Color(0xFF13100D),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 0),
    typography: _luxurySerif,
    texture: 'grain',
    motion: 'orchestrated',
  );

  static const neoBrutalistInk = ThemeStudioConfig(
    presetId: 'neo-brutalist',
    name: 'Neo-Brutalist Ink',
    tagline: 'Raw archival paper, razor 0px corners, bold 2px ink & vermilion',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF4F1EA),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFEBE6DC),
      border: Color(0xFF18181B),
      fg: Color(0xFF111111),
      muted: Color(0xFF52525B),
      accent: Color(0xFFFF4D00),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 0, borderWidthPx: 2, elevation: 0),
    typography: _brutalist,
    texture: 'none',
    motion: 'subtle',
  );

  static const phosphorCrtTerminal = ThemeStudioConfig(
    presetId: 'phosphor-crt',
    name: 'Phosphor CRT Terminal',
    tagline: 'Deep emerald command deck with retro scanline atmosphere',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF050A07),
      surface: Color(0xFF0A140E),
      surface2: Color(0xFF102016),
      border: Color(0xFF1B3B27),
      fg: Color(0xFFD1FAE5),
      muted: Color(0xFF6EE7B7),
      accent: Color(0xFF34D399),
      accentFg: Color(0xFF050A07),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 4, borderWidthPx: 1, elevation: 0),
    typography: _terminalMono,
    texture: 'scanlines',
    motion: 'subtle',
  );

  static const editorialAlabaster = ThemeStudioConfig(
    presetId: 'editorial-alabaster',
    name: 'Editorial Alabaster',
    tagline: 'Warm museum alabaster, ink typography & subtle fine paper grain',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFFAF8F5),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFF3EFE8),
      border: Color(0xFFE4DDD2),
      fg: Color(0xFF181614),
      muted: Color(0xFF70685F),
      accent: Color(0xFF181614),
      accentFg: Color(0xFFFAF8F5),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: _luxurySerif,
    texture: 'grain',
    motion: 'orchestrated',
  );

  static const linearPrecision = ThemeStudioConfig(
    presetId: 'linear-precision',
    name: 'Linear Precision',
    tagline: 'Void-black canvas, hairline borders & electric violet precision',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF08090A),
      surface: Color(0xFF111214),
      surface2: Color(0xFF191A1E),
      border: Color(0xFF222326),
      fg: Color(0xFFF7F8F8),
      muted: Color(0xFF8A8F98),
      accent: Color(0xFF5E6AD2),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const stripeFintech = ThemeStudioConfig(
    presetId: 'stripe-fintech',
    name: 'Stripe Fintech',
    tagline: 'Luminous fintech slate, crisp white cards & signature blurple',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF6F9FC),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFEFF3F9),
      border: Color(0xFFE3E8EE),
      fg: Color(0xFF0A2540),
      muted: Color(0xFF425466),
      accent: Color(0xFF635BFF),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 2),
    typography: _classic,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const claudeEditorial = ThemeStudioConfig(
    presetId: 'claude-editorial',
    name: 'Claude Editorial',
    tagline: 'Warm academic ivory, charcoal ink & terracotta restraint',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFFAF9F5),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFF0EEE6),
      border: Color(0xFFE2DFD5),
      fg: Color(0xFF141413),
      muted: Color(0xFF6B6A65),
      accent: Color(0xFFD97757),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 14, borderWidthPx: 1, elevation: 0),
    typography: _luxurySerif,
    texture: 'grain',
    motion: 'subtle',
  );

  static const vercelMonochrome = ThemeStudioConfig(
    presetId: 'vercel-monochrome',
    name: 'Vercel Monochrome',
    tagline: 'Stark void-black, razor-sharp contrast & electric blue',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF000000),
      surface: Color(0xFF0A0A0A),
      surface2: Color(0xFF141414),
      border: Color(0xFF262626),
      fg: Color(0xFFEDEDED),
      muted: Color(0xFF888888),
      accent: Color(0xFF0070F3),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 8, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'subtle',
  );

  static const notionWorkspace = ThemeStudioConfig(
    presetId: 'notion-paper',
    name: 'Notion Workspace',
    tagline: 'Warm paper canvas, gentle borders & human-friendly ink',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF7F6F3),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFEFECE6),
      border: Color(0xFFE3E2DE),
      fg: Color(0xFF37352F),
      muted: Color(0xFF787774),
      accent: Color(0xFF2383E2),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: _classic,
    texture: 'none',
    motion: 'subtle',
  );

  static const appleMinimal = ThemeStudioConfig(
    presetId: 'apple-minimal',
    name: 'Apple Minimal',
    tagline: 'Crisp silver-white surfaces, generous calm & classic blue',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF5F5F7),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFE8E8ED),
      border: Color(0xFFD2D2D7),
      fg: Color(0xFF1D1D1F),
      muted: Color(0xFF6E6E73),
      accent: Color(0xFF0071E3),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 16, borderWidthPx: 1, elevation: 1),
    typography: _classic,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const raycastCommand = ThemeStudioConfig(
    presetId: 'raycast-command',
    name: 'Raycast Command',
    tagline: 'Pure dark launcher canvas, 1px borders & crisp coral accent',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF07080A),
      surface: Color(0xFF111214),
      surface2: Color(0xFF1C1D20),
      border: Color(0xFF282A2F),
      fg: Color(0xFFFFFFFF),
      muted: Color(0xFF8E929B),
      accent: Color(0xFFFF6363),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const figmaCanvas = ThemeStudioConfig(
    presetId: 'figma-canvas',
    name: 'Figma Canvas',
    tagline: 'Studio light canvas, crisp geometric ink & electric blue',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF5F5F5),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFEAEAEA),
      border: Color(0xFFD4D4D4),
      fg: Color(0xFF1E1E1E),
      muted: Color(0xFF6B6B6B),
      accent: Color(0xFF0D99FF),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 1),
    typography: _editorialTech,
    texture: 'grid',
    motion: 'orchestrated',
  );

  static const airbnbRausch = ThemeStudioConfig(
    presetId: 'airbnb-rausch',
    name: 'Airbnb Rausch',
    tagline: 'Warm white gallery, soft rounded cards & signature Rausch pink',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFFFFFFF),
      surface: Color(0xFFF7F7F7),
      surface2: Color(0xFFEBEBEB),
      border: Color(0xFFDDDDDD),
      fg: Color(0xFF222222),
      muted: Color(0xFF717171),
      accent: Color(0xFFFF385C),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 16, borderWidthPx: 1, elevation: 2),
    typography: _classic,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const cohereCoral = ThemeStudioConfig(
    presetId: 'cohere-coral',
    name: 'Cohere Coral',
    tagline: 'Deep forest-slate enterprise AI & vibrant coral highlights',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF111615),
      surface: Color(0xFF19211F),
      surface2: Color(0xFF222D2A),
      border: Color(0xFF2F3E39),
      fg: Color(0xFFF3F6F4),
      muted: Color(0xFF9BA8A3),
      accent: Color(0xFFFF7759),
      accentFg: Color(0xFF111615),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const elevenLabsStudio = ThemeStudioConfig(
    presetId: 'elevenlabs-studio',
    name: 'ElevenLabs Studio',
    tagline: 'Cinematic dark audio studio with waveform violet glow',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF0B0B0D),
      surface: Color(0xFF141418),
      surface2: Color(0xFF1E1E24),
      border: Color(0xFF2C2C35),
      fg: Color(0xFFFAFAFA),
      muted: Color(0xFF9A9AA6),
      accent: Color(0xFF8B5CF6),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 14, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const deepSeekSky = ThemeStudioConfig(
    presetId: 'deepseek-sky',
    name: 'DeepSeek Sky',
    tagline: 'Airy pale-sky canvas, crisp glass cards & deep cobalt blue',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF3F8FF),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFE6F0FF),
      border: Color(0xFFCCE0FF),
      fg: Color(0xFF0F172A),
      muted: Color(0xFF526581),
      accent: Color(0xFF4D6BFE),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 14, borderWidthPx: 1, elevation: 1),
    typography: _classic,
    texture: 'none',
    motion: 'subtle',
  );

  static const geminiSpark = ThemeStudioConfig(
    presetId: 'gemini-spark',
    name: 'Gemini Spark',
    tagline: 'Warm Google assistant shell, soft pills & radiant blue spark',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFF8F9FA),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFEEF2F8),
      border: Color(0xFFDCE3EE),
      fg: Color(0xFF1F1F1F),
      muted: Color(0xFF5F6368),
      accent: Color(0xFF1A73E8),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 18, borderWidthPx: 1, elevation: 1),
    typography: _classic,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const perplexityTeal = ThemeStudioConfig(
    presetId: 'perplexity-teal',
    name: 'Perplexity Teal',
    tagline: 'Clean off-white research shell, deep navy ink & crisp teal',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFFCFCF9),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFF3F3EE),
      border: Color(0xFFE5E5DF),
      fg: Color(0xFF13343B),
      muted: Color(0xFF5D7276),
      accent: Color(0xFF20808D),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'subtle',
  );

  static const cursorIde = ThemeStudioConfig(
    presetId: 'cursor-ide',
    name: 'Cursor IDE',
    tagline: 'AI-first dark editor canvas with razor cyan highlights',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF0D0E12),
      surface: Color(0xFF14161D),
      surface2: Color(0xFF1C1F28),
      border: Color(0xFF2A2E3B),
      fg: Color(0xFFECEEF4),
      muted: Color(0xFF8E95A8),
      accent: Color(0xFF38BDF8),
      accentFg: Color(0xFF0D0E12),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: _terminalMono,
    texture: 'none',
    motion: 'subtle',
  );

  static const resendNoir = ThemeStudioConfig(
    presetId: 'resend-noir',
    name: 'Resend Noir',
    tagline: 'Near-black developer minimalism with editorial serif & amber',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF09090B),
      surface: Color(0xFF121215),
      surface2: Color(0xFF1B1B1F),
      border: Color(0xFF27272A),
      fg: Color(0xFFFAFAFA),
      muted: Color(0xFFA1A1AA),
      accent: Color(0xFFF59E0B),
      accentFg: Color(0xFF09090B),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: _luxurySerif,
    texture: 'grain',
    motion: 'orchestrated',
  );

  static const posthogCream = ThemeStudioConfig(
    presetId: 'posthog-cream',
    name: 'PostHog Cream',
    tagline: 'Warm cream analytics canvas with bold playful orange',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFEEEFE9),
      surface: Color(0xFFF8F9F4),
      surface2: Color(0xFFE5E7DF),
      border: Color(0xFFD0D2C8),
      fg: Color(0xFF1D1F27),
      muted: Color(0xFF5B5E68),
      accent: Color(0xFFF54E00),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1.5, elevation: 0),
    typography: _brutalist,
    texture: 'grain',
    motion: 'subtle',
  );

  static const todoistCalm = ThemeStudioConfig(
    presetId: 'todoist-calm',
    name: 'Todoist Calm',
    tagline: 'Warm tactile productivity off-white & signature crimson',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFFEFDFC),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFF6F3F0),
      border: Color(0xFFE6E1DC),
      fg: Color(0xFF202020),
      muted: Color(0xFF666666),
      accent: Color(0xFFE44332),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 1),
    typography: _classic,
    texture: 'none',
    motion: 'subtle',
  );

  static const supabaseEmerald = ThemeStudioConfig(
    presetId: 'supabase-emerald',
    name: 'Supabase Emerald',
    tagline: 'Deep charcoal developer dark mode & electric emerald',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF121212),
      surface: Color(0xFF1C1C1C),
      surface2: Color(0xFF242424),
      border: Color(0xFF2E2E2E),
      fg: Color(0xFFEDEDED),
      muted: Color(0xFF8F8F8F),
      accent: Color(0xFF3ECF8E),
      accentFg: Color(0xFF0A1F16),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'subtle',
  );

  static const githubPrimer = ThemeStudioConfig(
    presetId: 'github-primer',
    name: 'GitHub Primer',
    tagline: 'Dimmed midnight slate, crisp 1px borders & Primer blue',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF0D1117),
      surface: Color(0xFF161B22),
      surface2: Color(0xFF21262D),
      border: Color(0xFF30363D),
      fg: Color(0xFFE6EDF3),
      muted: Color(0xFF8B949E),
      accent: Color(0xFF2F81F7),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 10, borderWidthPx: 1, elevation: 0),
    typography: _classic,
    texture: 'none',
    motion: 'subtle',
  );

  static const spotifyStage = ThemeStudioConfig(
    presetId: 'spotify-stage',
    name: 'Spotify Stage',
    tagline: 'High-contrast charcoal stage & vibrant acoustic green',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF121212),
      surface: Color(0xFF181818),
      surface2: Color(0xFF282828),
      border: Color(0xFF333333),
      fg: Color(0xFFFFFFFF),
      muted: Color(0xFFB3B3B3),
      accent: Color(0xFF1DB954),
      accentFg: Color(0xFF07140C),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 14, borderWidthPx: 1, elevation: 2),
    typography: _classic,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const framerMotion = ThemeStudioConfig(
    presetId: 'framer-motion',
    name: 'Framer Motion',
    tagline: 'Pitch-black interactive canvas & vibrant kinetic blue',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF050505),
      surface: Color(0xFF111111),
      surface2: Color(0xFF1A1A1A),
      border: Color(0xFF262626),
      fg: Color(0xFFFFFFFF),
      muted: Color(0xFF8A8A8A),
      accent: Color(0xFF0099FF),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 14, borderWidthPx: 1, elevation: 0),
    typography: _editorialTech,
    texture: 'none',
    motion: 'orchestrated',
  );

  static const tailwindSlate = ThemeStudioConfig(
    presetId: 'tailwind-slate',
    name: 'Tailwind Slate',
    tagline: 'Classic developer slate-900 with crisp Sky-400 highlights',
    brightness: Brightness.dark,
    colors: ThemeStudioColors(
      bg: Color(0xFF0F172A),
      surface: Color(0xFF1E293B),
      surface2: Color(0xFF334155),
      border: Color(0xFF475569),
      fg: Color(0xFFF8FAFC),
      muted: Color(0xFF94A3B8),
      accent: Color(0xFF38BDF8),
      accentFg: Color(0xFF0F172A),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 1),
    typography: _editorialTech,
    texture: 'grid',
    motion: 'subtle',
  );

  static const openaiClean = ThemeStudioConfig(
    presetId: 'openai-clean',
    name: 'OpenAI Clean',
    tagline: 'Pure minimalist paper white, crisp ink & signature emerald',
    brightness: Brightness.light,
    colors: ThemeStudioColors(
      bg: Color(0xFFFFFFFF),
      surface: Color(0xFFF9F9F9),
      surface2: Color(0xFFECECEC),
      border: Color(0xFFE0E0E0),
      fg: Color(0xFF0D0D0D),
      muted: Color(0xFF6E6E80),
      accent: Color(0xFF10A37F),
      accentFg: Color(0xFFFFFFFF),
    ),
    geometry: ThemeStudioGeometry(radiusPx: 12, borderWidthPx: 1, elevation: 0),
    typography: _classic,
    texture: 'none',
    motion: 'subtle',
  );

  static const List<ThemeStudioConfig> all = [
    lifeOsDefault,
    obsidianLedger,
    desertGoldLuxury,
    neoBrutalistInk,
    phosphorCrtTerminal,
    editorialAlabaster,
    linearPrecision,
    stripeFintech,
    claudeEditorial,
    vercelMonochrome,
    notionWorkspace,
    appleMinimal,
    raycastCommand,
    figmaCanvas,
    airbnbRausch,
    cohereCoral,
    elevenLabsStudio,
    deepSeekSky,
    geminiSpark,
    perplexityTeal,
    cursorIde,
    resendNoir,
    posthogCream,
    todoistCalm,
    supabaseEmerald,
    githubPrimer,
    spotifyStage,
    framerMotion,
    tailwindSlate,
    openaiClean,
  ];
}
