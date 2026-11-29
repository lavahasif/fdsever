import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/app_navigator.dart';
import '../../focus_guard/screens/motivation_reader_screen.dart';
import '../../focus_guard/screens/prayer_intervention_screen.dart';
import '../models/domain_validator.dart';
import '../models/siteguard_models.dart';
import '../services/siteguard_native_channel.dart';
import '../services/siteguard_pin_service.dart';

final siteGuardChannelProvider = Provider<SiteGuardNativeChannel>((ref) {
  return SiteGuardNativeChannel();
});

final siteGuardPinServiceProvider = Provider<SiteGuardPinService>((ref) {
  return SiteGuardPinService();
});

final siteGuardProvider =
    NotifierProvider<SiteGuardNotifier, SiteGuardState>(SiteGuardNotifier.new);

class SiteGuardNotifier extends Notifier<SiteGuardState> {
  StreamSubscription<Map<String, dynamic>>? _eventSub;

  SiteGuardNativeChannel get _channel => ref.read(siteGuardChannelProvider);
  SiteGuardPinService get _pinService => ref.read(siteGuardPinServiceProvider);

  @override
  SiteGuardState build() {
    ref.onDispose(() {
      _eventSub?.cancel();
    });

    Future.microtask(_initialize);
    return const SiteGuardState();
  }

  Future<void> _initialize() async {
    _channel.setDiversionHandler(_openDiversionScreen);

    _eventSub?.cancel();
    _eventSub = _channel.events().listen(_handleNativeEvent);

    await refreshAll();

    final pending = await _channel.consumePendingDiversion();
    if (pending != null) {
      _openDiversionScreen(
        pending['mode'] ?? 'dhikr',
        pending['domain'] ?? '',
      );
    }
  }

  void _handleNativeEvent(Map<String, dynamic> event) {
    final type = event['type'] as String?;
    if (type == 'service_status') {
      final enabled = event['enabled'] as bool? ?? false;
      state = state.copyWith(isServiceEnabled: enabled);
      refreshOffHistory();
    } else if (type == 'blocked') {
      final domain = event['domain'] as String? ?? '';
      final ts = (event['timestamp'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch;
      state = state.copyWith(
        blocksToday: state.blocksToday + 1,
        lastBlockEvent: SiteGuardBlockEvent(
          domain: domain,
          timestamp: DateTime.fromMillisecondsSinceEpoch(ts),
        ),
      );
    }
  }

  void _openDiversionScreen(String mode, String domain) {
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    if (mode == 'motivation') {
      nav.push(
        MaterialPageRoute(
          builder: (_) => MotivationReaderScreen(
            reason: 'SiteGuard Blocked: $domain',
            blockedPackage: domain,
          ),
        ),
      );
    } else {
      nav.push(
        MaterialPageRoute(
          builder: (_) => PrayerInterventionScreen(
            blockedPackage: domain,
            targetAppName: domain,
            blockReason: 'SiteGuard Blocked: $domain',
          ),
        ),
      );
    }
  }

  Future<void> refreshAll() async {
    try {
      final results = await Future.wait([
        _channel.isServiceEnabled(),
        _channel.hasNotificationPermission(),
        _channel.isBatteryOptimizationIgnored(),
        _channel.hasWriteSecureSettings(),
        _channel.getAdvancedAutoReenable(),
        _channel.isDnsVpnEnabled(),
        _channel.getBlocklist(),
        _channel.getMessage(),
        _channel.getOverlayAction(),
        _channel.getDiversionMode(),
        _channel.isOperaInstalled(),
        _channel.getBlocksToday(),
        _channel.getOffHistory(),
        _channel.getUrlFieldIds(),
        _channel.getPackageName(),
        _pinService.isPinEnabled(),
        _pinService.isRequireDhikrEnabled(),
        _pinService.isOnboardingCompleted(),
        _channel.getCustomVideoConfig(),
        _channel.isYoutubeAutoKillEnabled(),
      ]);

      final videoCfg = results[18] as Map<String, String>;

      state = state.copyWith(
        isLoading: false,
        isServiceEnabled: results[0] as bool,
        hasNotificationPermission: results[1] as bool,
        isBatteryOptimizationIgnored: results[2] as bool,
        hasWriteSecureSettings: results[3] as bool,
        advancedAutoReenable: results[4] as bool,
        isDnsVpnEnabled: results[5] as bool,
        blocklist: results[6] as List<String>,
        customMessage: results[7] as String,
        overlayAction: results[8] as OverlayExitAction,
        diversionMode: results[9] as SiteGuardDiversionMode,
        installedOperaPackages: results[10] as List<String>,
        blocksToday: results[11] as int,
        offHistory: results[12] as List<OffTimeGap>,
        urlFieldIds: results[13] as List<String>,
        packageName: results[14] as String,
        isPinEnabled: results[15] as bool,
        requireDhikrForUnblock: results[16] as bool,
        onboardingCompleted: results[17] as bool,
        customVideoSource: videoCfg['source'] ?? '',
        customVideoLabel: videoCfg['label'] ?? '',
        youtubeAutoKillEnabled: results[19] as bool,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> refreshPermissionsAndStatus() async {
    final results = await Future.wait([
      _channel.isServiceEnabled(),
      _channel.hasNotificationPermission(),
      _channel.isBatteryOptimizationIgnored(),
      _channel.hasWriteSecureSettings(),
      _channel.isOperaInstalled(),
      _channel.getBlocksToday(),
      _channel.getOffHistory(),
      _channel.isDnsVpnEnabled(),
    ]);
    state = state.copyWith(
      isServiceEnabled: results[0] as bool,
      hasNotificationPermission: results[1] as bool,
      isBatteryOptimizationIgnored: results[2] as bool,
      hasWriteSecureSettings: results[3] as bool,
      installedOperaPackages: results[4] as List<String>,
      blocksToday: results[5] as int,
      offHistory: results[6] as List<OffTimeGap>,
      isDnsVpnEnabled: results[7] as bool,
    );
  }

  Future<void> refreshOffHistory() async {
    final history = await _channel.getOffHistory();
    state = state.copyWith(offHistory: history);
  }

  Future<bool> addDomain(String raw) async {
    final normalized =
        DomainValidator.normalizeRule(raw, strictNoSchemeOrPath: true);
    if (normalized == null) return false;
    if (state.blocklist.contains(normalized)) return false;

    final updated = [...state.blocklist, normalized]..sort();
    final saved = await _channel.setBlocklist(updated);
    state = state.copyWith(blocklist: saved);
    return true;
  }

  Future<void> removeDomain(String domain) async {
    final updated = state.blocklist.where((d) => d != domain).toList();
    final saved = await _channel.setBlocklist(updated);
    state = state.copyWith(blocklist: saved);
  }

  Future<int> importDomainsFromText(String rawText) async {
    final parsed = DomainValidator.parseBulkText(rawText);
    if (parsed.isEmpty) return 0;
    final merged = {...state.blocklist, ...parsed}.toList()..sort();
    final addedCount = merged.length - state.blocklist.length;
    final saved = await _channel.setBlocklist(merged);
    state = state.copyWith(blocklist: saved);
    return addedCount;
  }

  Future<void> updateMessage(String message) async {
    final saved = await _channel.setMessage(message);
    state = state.copyWith(customMessage: saved);
  }

  Future<void> setOverlayAction(OverlayExitAction action) async {
    await _channel.setOverlayAction(action);
    state = state.copyWith(overlayAction: action);
  }

  Future<void> setDiversionMode(SiteGuardDiversionMode mode) async {
    await _channel.setDiversionMode(mode);
    state = state.copyWith(diversionMode: mode);
  }

  Future<void> setAdvancedAutoReenable(bool enabled) async {
    await _channel.setAdvancedAutoReenable(enabled);
    state = state.copyWith(advancedAutoReenable: enabled);
  }

  Future<bool> setDnsVpnEnabled(bool enabled) async {
    final active = await _channel.setDnsVpnEnabled(enabled);
    state = state.copyWith(isDnsVpnEnabled: active);
    return active;
  }

  Future<void> setUrlFieldIds(List<String> ids) async {
    final saved = await _channel.setUrlFieldIds(ids);
    state = state.copyWith(urlFieldIds: saved);
  }

  Future<void> completeOnboarding() async {
    await _pinService.setOnboardingCompleted(true);
    state = state.copyWith(onboardingCompleted: true);
  }

  Future<void> reopenOnboarding() async {
    await _pinService.setOnboardingCompleted(false);
    state = state.copyWith(onboardingCompleted: false);
  }

  Future<void> setPin(String pin) async {
    await _pinService.setPin(pin);
    state = state.copyWith(isPinEnabled: true);
  }

  Future<void> clearPin() async {
    await _pinService.clearPin();
    state = state.copyWith(isPinEnabled: false);
  }

  Future<bool> verifyPin(String pin) => _pinService.verifyPin(pin);

  Future<void> setRequireDhikrForUnblock(bool enabled) async {
    await _pinService.setRequireDhikrEnabled(enabled);
    state = state.copyWith(requireDhikrForUnblock: enabled);
  }

  Future<void> setCustomVideo({required String source, String label = ''}) async {
    final cleanLabel = label.trim().isEmpty ? source.trim() : label.trim();
    await _channel.setCustomVideoConfig(source: source.trim(), label: cleanLabel);
    state = state.copyWith(
      customVideoSource: source.trim(),
      customVideoLabel: cleanLabel,
    );
  }

  Future<bool> playCustomVideoPreview({String reason = 'Custom Video Preview'}) {
    return _channel.playCustomVideo(reason: reason, isPreview: true);
  }

  Future<void> setYoutubeAutoKillEnabled(bool enabled) async {
    await _channel.setYoutubeAutoKillEnabled(enabled);
    state = state.copyWith(youtubeAutoKillEnabled: enabled);
  }
}
