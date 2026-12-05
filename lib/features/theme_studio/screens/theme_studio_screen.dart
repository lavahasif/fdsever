import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../models/theme_studio_presets.dart';
import '../models/theme_studio_tokens.dart';
import '../providers/theme_studio_provider.dart';

class ThemeStudioScreen extends ConsumerStatefulWidget {
  const ThemeStudioScreen({super.key});

  @override
  ConsumerState<ThemeStudioScreen> createState() => _ThemeStudioScreenState();
}

class _ThemeStudioScreenState extends ConsumerState<ThemeStudioScreen> {
  String _presetFilter = 'all'; // 'all' | 'dark' | 'light'
  String _searchQuery = '';

  Future<void> _showColorEditorDialog(
    BuildContext context,
    String tokenKey,
    String label,
    Color currentColor,
  ) async {
    Color working = currentColor;
    final hexCtrl = TextEditingController(
      text: ThemeStudioColors.colorToHex(currentColor).toUpperCase(),
    );
    String? hexError;

    const quickPalette = <Color>[
      Color(0xFF09090B),
      Color(0xFF121215),
      Color(0xFF18181B),
      Color(0xFF27272A),
      Color(0xFFFAFAFA),
      Color(0xFFA1A1AA),
      Color(0xFFFFFFFF),
      Color(0xFF4F46E5),
      Color(0xFFD4AF37),
      Color(0xFFF4F1EA),
      Color(0xFFFF4D00),
      Color(0xFF050A07),
      Color(0xFF34D399),
      Color(0xFF3B82F6),
      Color(0xFF8B5CF6),
      Color(0xFFEF4444),
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final r = (working.r * 255).round();
          final g = (working.g * 255).round();
          final b = (working.b * 255).round();

          void syncFromColor(Color next) {
            working = next;
            hexCtrl.text = ThemeStudioColors.colorToHex(next).toUpperCase();
            hexError = null;
          }

          return AlertDialog(
            title: Text('Edit $label ($tokenKey)', style: const TextStyle(fontSize: 16)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 44,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: working,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade600),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: hexCtrl,
                    decoration: InputDecoration(
                      labelText: 'Hex (#RRGGBB)',
                      errorText: hexError,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (val) {
                      final parsed = ThemeStudioColors.hexToColor(val);
                      if (parsed != null) {
                        setDialogState(() {
                          working = parsed;
                          hexError = null;
                        });
                      } else {
                        setDialogState(() => hexError = 'Invalid hex');
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  _rgbSlider('R', r, const Color(0xFFEF4444), (v) {
                    setDialogState(() => syncFromColor(Color.fromARGB(255, v, g, b)));
                  }),
                  _rgbSlider('G', g, const Color(0xFF10B981), (v) {
                    setDialogState(() => syncFromColor(Color.fromARGB(255, r, v, b)));
                  }),
                  _rgbSlider('B', b, const Color(0xFF3B82F6), (v) {
                    setDialogState(() => syncFromColor(Color.fromARGB(255, r, g, v)));
                  }),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: quickPalette.map((swatch) {
                      return GestureDetector(
                        onTap: () => setDialogState(() => syncFromColor(swatch)),
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: working.toARGB32() == swatch.toARGB32()
                                  ? const Color(0xFF10B981)
                                  : Colors.grey.shade600,
                              width: working.toARGB32() == swatch.toARGB32() ? 2.5 : 1,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  await ref
                      .read(themeStudioProvider.notifier)
                      .updateColor(tokenKey, working);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
    hexCtrl.dispose();
  }

  Widget _rgbSlider(
    String channel,
    int value,
    Color activeColor,
    ValueChanged<int> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text(channel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 255,
            activeColor: activeColor,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: 30,
          child: Text('$value', style: const TextStyle(fontSize: 11)),
        ),
      ],
    );
  }

  Future<void> _showImportJsonDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    String? err;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Import Theme JSON', style: TextStyle(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                maxLines: 8,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                decoration: InputDecoration(
                  hintText: 'Paste canonical Theme Studio JSON...',
                  errorText: err,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final ok = await ref
                    .read(themeStudioProvider.notifier)
                    .importFromJson(ctrl.text);
                if (!ok) {
                  setDialogState(() => err = 'Invalid Theme Studio JSON schema');
                  return;
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Import'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(themeStudioProvider);
    final notifier = ref.read(themeStudioProvider.notifier);
    final c = config.colors;

    final filteredPresets = ThemeStudioPresets.all.where((p) {
      if (_presetFilter == 'dark' && p.brightness != Brightness.dark) return false;
      if (_presetFilter == 'light' && p.brightness != Brightness.light) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return p.name.toLowerCase().contains(q) ||
            p.tagline.toLowerCase().contains(q) ||
            p.presetId.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final semanticTokens = <(String, String, Color)>[
      ('bg', 'Background', c.bg),
      ('surface', 'Surface', c.surface),
      ('surface2', 'Surface 2', c.surface2),
      ('border', 'Border', c.border),
      ('fg', 'Foreground', c.fg),
      ('muted', 'Muted Text', c.muted),
      ('accent', 'Accent', c.accent),
      ('accentFg', 'Accent Text', c.accentFg),
    ];

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.surface,
        foregroundColor: c.fg,
        title: const Text('Theme Studio (30 Presets)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            tooltip: 'Reset to Default',
            icon: const Icon(LucideIcons.rotateCcw, size: 18),
            onPressed: () async {
              await notifier.resetToDefault();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reset to Life OS Default preset')),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Live Preview Card
          Material(
            color: c.surface,
            elevation: config.geometry.elevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(config.geometry.radiusPx),
              side: BorderSide(color: c.border, width: config.geometry.borderWidthPx),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.surface2,
                          borderRadius: BorderRadius.circular(config.geometry.radiusPx),
                          border: Border.all(color: c.border),
                        ),
                        child: Text(
                          config.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: c.muted,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '128.40 MB/s',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: c.accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Live Token Preview',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: c.fg,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${config.typography.displayFont} + ${config.typography.bodyFont} • ${config.texture} • ${config.motion}',
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: BorderRadius.circular(config.geometry.radiusPx),
                        ),
                        child: Text(
                          'Primary Action',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: c.accentFg,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: c.surface2,
                          borderRadius: BorderRadius.circular(config.geometry.radiusPx),
                          border: Border.all(
                            color: c.border,
                            width: config.geometry.borderWidthPx,
                          ),
                        ),
                        child: Text(
                          'Secondary',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: c.fg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 2. Filterable 30-Preset Grid
          _sectionHeader(
            'Aesthetic Presets (${filteredPresets.length}/30)',
            'Filter by All / Dark / Light or search by name',
            c,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search 30 presets (Linear, Stripe, Claude...)',
                    prefixIcon: const Icon(LucideIcons.search, size: 16),
                    isDense: true,
                    filled: true,
                    fillColor: c.surface2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(config.geometry.radiusPx),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('All (30)')),
              ButtonSegment(value: 'dark', label: Text('Dark')),
              ButtonSegment(value: 'light', label: Text('Light')),
            ],
            selected: {_presetFilter},
            onSelectionChanged: (s) {
              if (s.isNotEmpty) setState(() => _presetFilter = s.first);
            },
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
            ),
            itemCount: filteredPresets.length,
            itemBuilder: (context, index) {
              final preset = filteredPresets[index];
              final selected = config.presetId == preset.presetId;
              return InkWell(
                borderRadius: BorderRadius.circular(preset.geometry.radiusPx),
                onTap: () => notifier.selectPreset(preset),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: preset.colors.surface,
                    borderRadius: BorderRadius.circular(preset.geometry.radiusPx),
                    border: Border.all(
                      color: selected ? preset.colors.accent : preset.colors.border,
                      width: selected ? 2 : preset.geometry.borderWidthPx,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _swatchDot(preset.colors.bg, preset.colors.border),
                          const SizedBox(width: 4),
                          _swatchDot(preset.colors.surface2, preset.colors.border),
                          const SizedBox(width: 4),
                          _swatchDot(preset.colors.accent, preset.colors.border),
                          const Spacer(),
                          if (selected)
                            Icon(LucideIcons.checkCircle2, size: 16, color: preset.colors.accent),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        preset.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: preset.colors.fg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        preset.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: preset.colors.muted),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 22),

          // 3. Custom Semantic Color Tokens
          _sectionHeader('Semantic Color Tokens', 'Tap any token to customize (switches to Custom mode)', c),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(config.geometry.radiusPx),
              border: Border.all(color: c.border, width: config.geometry.borderWidthPx),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text('Adapt Brightness', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.fg)),
                    const Spacer(),
                    SegmentedButton<Brightness>(
                      segments: const [
                        ButtonSegment(value: Brightness.dark, label: Text('Dark')),
                        ButtonSegment(value: Brightness.light, label: Text('Light')),
                      ],
                      selected: {config.brightness},
                      onSelectionChanged: (s) {
                        if (s.isNotEmpty) notifier.setBrightness(s.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: semanticTokens.map((item) {
                    final (key, label, color) = item;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _showColorEditorDialog(context, key, label, color),
                      child: Container(
                        width: 155,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: c.surface2,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            _swatchDot(color, c.border, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.fg)),
                                  Text(
                                    ThemeStudioColors.colorToHex(color).toUpperCase(),
                                    style: TextStyle(fontSize: 10, fontFamily: 'monospace', color: c.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 4. Typography Pairing Selector (5 pairings)
          _sectionHeader('Typography Pairing (5 Curated)', 'Google Fonts Display, Body, and Monospace pairings', c),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(config.geometry.radiusPx),
              border: Border.all(color: c.border, width: config.geometry.borderWidthPx),
            ),
            child: RadioGroup<String>(
              groupValue: config.typography.id,
              onChanged: (id) {
                final match = TypographyPairing.curated.where((p) => p.id == id).firstOrNull;
                if (match != null) notifier.selectTypographyPairing(match);
              },
              child: Column(
                children: TypographyPairing.curated.map((p) {
                  return RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: p.id,
                    title: Text(p.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.fg)),
                    subtitle: Text(
                      'Mono: ${p.monoFont} (tabular-nums)',
                      style: TextStyle(fontSize: 11, color: c.muted),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 22),

          // 5. Geometry & Atmosphere Controls
          _sectionHeader('Geometry & Atmosphere', 'Corner radius (0-24px), border (0.5-3px), elevation (0-8), texture & motion', c),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(config.geometry.radiusPx),
              border: Border.all(color: c.border, width: config.geometry.borderWidthPx),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Corner Radius', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.fg)),
                    const Spacer(),
                    Text('${config.geometry.radiusPx.round()}px', style: TextStyle(fontSize: 12, color: c.muted)),
                  ],
                ),
                Slider(
                  value: config.geometry.radiusPx.clamp(0.0, 24.0),
                  min: 0,
                  max: 24,
                  divisions: 24,
                  onChanged: (v) => notifier.updateGeometry(radiusPx: v),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('Border Weight', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.fg)),
                    const Spacer(),
                    Text('${config.geometry.borderWidthPx.toStringAsFixed(1)}px', style: TextStyle(fontSize: 12, color: c.muted)),
                  ],
                ),
                Slider(
                  value: config.geometry.borderWidthPx.clamp(0.5, 3.0),
                  min: 0.5,
                  max: 3.0,
                  divisions: 5,
                  onChanged: (v) => notifier.updateGeometry(borderWidthPx: v),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('Card Elevation', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.fg)),
                    const Spacer(),
                    Text('${config.geometry.elevation.round()}', style: TextStyle(fontSize: 12, color: c.muted)),
                  ],
                ),
                Slider(
                  value: config.geometry.elevation.clamp(0.0, 8.0),
                  min: 0,
                  max: 8,
                  divisions: 8,
                  onChanged: (v) => notifier.updateGeometry(elevation: v),
                ),
                const SizedBox(height: 10),
                Text('Surface Texture', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.fg)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'none', label: Text('None')),
                    ButtonSegment(value: 'grid', label: Text('Grid')),
                    ButtonSegment(value: 'grain', label: Text('Grain')),
                    ButtonSegment(value: 'scanlines', label: Text('Scanlines')),
                  ],
                  selected: {config.texture},
                  onSelectionChanged: (s) {
                    if (s.isNotEmpty) notifier.updateAtmosphere(texture: s.first);
                  },
                ),
                const SizedBox(height: 14),
                Text('Motion Choreography', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.fg)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'orchestrated', label: Text('Orchestrated')),
                    ButtonSegment(value: 'subtle', label: Text('Subtle')),
                    ButtonSegment(value: 'none', label: Text('None')),
                  ],
                  selected: {config.motion},
                  onSelectionChanged: (s) {
                    if (s.isNotEmpty) notifier.updateAtmosphere(motion: s.first);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 6. Export / Import JSON Portability
          _sectionHeader('Token Portability (JSON)', 'Share or backup your canonical Theme Studio JSON', c),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: notifier.exportJson()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Theme JSON copied to clipboard')),
                  );
                },
                icon: const Icon(LucideIcons.copy, size: 15),
                label: const Text('Copy Theme JSON'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showImportJsonDialog(context),
                icon: const Icon(LucideIcons.download, size: 15),
                label: const Text('Import JSON'),
              ),
              OutlinedButton.icon(
                onPressed: () => notifier.resetToDefault(),
                icon: const Icon(LucideIcons.rotateCcw, size: 15),
                label: const Text('Reset Default'),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle, ThemeStudioColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: c.fg)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(fontSize: 11.5, color: c.muted)),
      ],
    );
  }

  Widget _swatchDot(Color color, Color border, {double size = 14}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: border),
      ),
    );
  }
}
