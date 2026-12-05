import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/theme_studio_presets.dart';
import '../models/theme_studio_tokens.dart';

final themeStudioProvider =
    NotifierProvider<ThemeStudioNotifier, ThemeStudioConfig>(
  ThemeStudioNotifier.new,
);

class ThemeStudioNotifier extends Notifier<ThemeStudioConfig> {
  static const String _storageKey = 'theme_studio_config_v1';
  static const String _legacyKey = 'fdserver_theme_studio_tokens_v1';

  @override
  ThemeStudioConfig build() {
    Future.microtask(_loadFromStorage);
    return ThemeStudioPresets.obsidianLedger;
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey) ?? prefs.getString(_legacyKey);
      if (raw == null || raw.isEmpty) return;
      final parsed = ThemeStudioConfig.tryFromJsonString(raw);
      if (parsed != null) {
        state = parsed;
        ThemeStudioBridge.sync(
          parsed.toThemeExtension(),
          isDefault: parsed.presetId == 'debtfree-default',
        );
      }
    } catch (_) {}
  }

  Future<void> _save(ThemeStudioConfig next) async {
    state = next;
    ThemeStudioBridge.sync(
      next.toThemeExtension(),
      isDefault: next.presetId == 'debtfree-default',
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, next.toPrettyJson());
    } catch (_) {}
  }

  Future<void> selectPreset(ThemeStudioConfig preset) async {
    await _save(preset);
  }

  Future<void> setBrightness(Brightness brightness) async {
    await _save(state.adaptToBrightness(brightness));
  }

  Future<void> updateColor(String tokenName, Color color) async {
    final c = state.colors;
    final updated = switch (tokenName) {
      'bg' => c.copyWith(bg: color),
      'surface' => c.copyWith(surface: color),
      'surface2' => c.copyWith(surface2: color),
      'border' => c.copyWith(border: color),
      'fg' => c.copyWith(fg: color),
      'muted' => c.copyWith(muted: color),
      'accent' => c.copyWith(accent: color),
      'accentFg' => c.copyWith(accentFg: color),
      _ => c,
    };
    await _save(
      state.copyWith(
        presetId: 'custom',
        name: 'Custom Theme',
        colors: updated,
      ),
    );
  }

  Future<void> updateGeometry({
    double? radiusPx,
    double? borderWidthPx,
    double? elevation,
  }) async {
    await _save(
      state.copyWith(
        presetId: 'custom',
        name: 'Custom Theme',
        geometry: state.geometry.copyWith(
          radiusPx: radiusPx,
          borderWidthPx: borderWidthPx,
          elevation: elevation,
        ),
      ),
    );
  }

  Future<void> selectTypographyPairing(TypographyPairing pairing) async {
    await _save(
      state.copyWith(
        presetId: 'custom',
        name: 'Custom Theme',
        typography: pairing,
      ),
    );
  }

  Future<void> updateAtmosphere({String? texture, String? motion}) async {
    await _save(
      state.copyWith(
        presetId: 'custom',
        name: 'Custom Theme',
        texture: texture,
        motion: motion,
      ),
    );
  }

  Future<bool> importFromJson(String rawJson) async {
    final parsed = ThemeStudioConfig.tryFromJsonString(rawJson);
    if (parsed == null) return false;
    await _save(parsed);
    return true;
  }

  String exportJson() => state.toPrettyJson();

  Future<void> resetToDefault() async {
    await _save(ThemeStudioPresets.lifeOsDefault);
  }
}
