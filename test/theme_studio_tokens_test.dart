import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fdserver/features/theme_studio/models/theme_studio_presets.dart';
import 'package:fdserver/features/theme_studio/models/theme_studio_tokens.dart';

void main() {
  group('ThemeStudioPresets & canonical JSON round-trip', () {
    test('all 30 curated presets round-trip cleanly through JSON', () {
      expect(ThemeStudioPresets.all.length, 30);
      expect(TypographyPairing.curated.length, 5);

      for (final preset in ThemeStudioPresets.all) {
        final jsonStr = preset.toPrettyJson();
        final parsed = ThemeStudioConfig.tryFromJsonString(jsonStr);
        expect(parsed, isNotNull, reason: 'Failed to parse ${preset.presetId}');
        expect(parsed!.presetId, preset.presetId);
        expect(parsed.name, preset.name);
        expect(parsed.brightness, preset.brightness);
        expect(parsed.colors.bg.toARGB32(), preset.colors.bg.toARGB32());
        expect(parsed.colors.accent.toARGB32(), preset.colors.accent.toARGB32());
        expect(parsed.geometry.radiusPx, preset.geometry.radiusPx);
        expect(parsed.geometry.borderWidthPx, preset.geometry.borderWidthPx);
        expect(parsed.geometry.elevation, preset.geometry.elevation);
        expect(parsed.typography.id, preset.typography.id);
        expect(parsed.texture, preset.texture);
        expect(parsed.motion, preset.motion);
      }
    });

    test('adaptToBrightness switches debtfree-default and preserves curated accents', () {
      final darkDefault = ThemeStudioPresets.lifeOsDefault.adaptToBrightness(Brightness.dark);
      expect(darkDefault.brightness, Brightness.dark);
      expect(darkDefault.colors.bg, const Color(0xFF0F172A));

      final lightLinear = ThemeStudioPresets.linearPrecision.adaptToBrightness(Brightness.light);
      expect(lightLinear.brightness, Brightness.light);
      expect(lightLinear.colors.accent, ThemeStudioPresets.linearPrecision.colors.accent);
      expect(lightLinear.colors.bg.computeLuminance() > 0.5, isTrue);
    });

    test('rejects invalid JSON gracefully', () {
      expect(ThemeStudioConfig.tryFromJsonString('not json'), isNull);
      expect(ThemeStudioConfig.tryFromJsonString('[]'), isNull);
    });

    test('ThemeExtension lerp, copyWith, and derived colors preserve tokens', () {
      final a = ThemeStudioPresets.obsidianLedger.toThemeExtension();
      final b = ThemeStudioPresets.neoBrutalistInk.toThemeExtension();
      final mid = a.lerp(b, 0.5);
      expect(mid.radius, closeTo(4.0, 0.01));
      expect(mid.borderWidth, closeTo(1.5, 0.01));
      expect(a.isDarkSurface, isTrue);
      expect(b.isDarkSurface, isFalse);
      final copied = a.copyWith(texture: 'scanlines', elevation: 4);
      expect(copied.texture, 'scanlines');
      expect(copied.elevation, 4);
    });
  });
}
