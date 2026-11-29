import 'package:flutter_test/flutter_test.dart';
import 'package:fdserver/features/theme_studio/models/theme_studio_tokens.dart';

void main() {
  group('ThemeStudioConfig canonical JSON round-trip', () {
    test('all 5 curated presets round-trip cleanly through JSON', () {
      expect(ThemeStudioConfig.presets.length, 5);
      for (final preset in ThemeStudioConfig.presets) {
        final jsonStr = preset.toPrettyJson();
        final parsed = ThemeStudioConfig.tryFromJsonString(jsonStr);
        expect(parsed, isNotNull);
        expect(parsed!.presetId, preset.presetId);
        expect(parsed.name, preset.name);
        expect(parsed.brightness, preset.brightness);
        expect(parsed.colors.bg.toARGB32(), preset.colors.bg.toARGB32());
        expect(parsed.colors.accent.toARGB32(), preset.colors.accent.toARGB32());
        expect(parsed.geometry.radiusPx, preset.geometry.radiusPx);
        expect(parsed.geometry.borderWidthPx, preset.geometry.borderWidthPx);
        expect(parsed.typography.id, preset.typography.id);
        expect(parsed.texture, preset.texture);
        expect(parsed.motion, preset.motion);
      }
    });

    test('rejects invalid JSON gracefully', () {
      expect(ThemeStudioConfig.tryFromJsonString('not json'), isNull);
      expect(ThemeStudioConfig.tryFromJsonString('[]'), isNull);
    });

    test('ThemeExtension lerp and copyWith preserve tokens', () {
      final a = ThemeStudioConfig.obsidianLedger.toThemeExtension();
      final b = ThemeStudioConfig.neoBrutalistInk.toThemeExtension();
      final mid = a.lerp(b, 0.5);
      expect(mid.radius, closeTo(4.0, 0.01));
      expect(mid.borderWidth, closeTo(1.5, 0.01));
      final copied = a.copyWith(texture: 'scanlines');
      expect(copied.texture, 'scanlines');
    });
  });
}
