import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/siteguard_models.dart';

typedef SiteGuardDiversionCallback = void Function(String mode, String domain);

/// Typed wrapper around `MethodChannel("siteguard/native")` and `EventChannel("siteguard/events")`.
class SiteGuardNativeChannel {
  static const MethodChannel _method = MethodChannel('siteguard/native');
  static const EventChannel _events = EventChannel('siteguard/events');

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  Stream<Map<String, dynamic>>? _eventStream;

  void setDiversionHandler(SiteGuardDiversionCallback callback) {
    if (!_isAndroid) return;
    _method.setMethodCallHandler((call) async {
      if (call.method == 'onDiversionRequested') {
        final args = Map<String, dynamic>.from(call.arguments as Map? ?? {});
        final mode = (args['mode'] as String?) ?? 'dhikr';
        final domain = (args['domain'] as String?) ?? '';
        callback(mode, domain);
      }
    });
  }

  Stream<Map<String, dynamic>> events() {
    if (!_isAndroid) return const Stream.empty();
    _eventStream ??= _events.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return Map<String, dynamic>.from(event);
      }
      return <String, dynamic>{};
    });
    return _eventStream!;
  }

  Future<Map<String, String>?> consumePendingDiversion() async {
    if (!_isAndroid) return null;
    final res = await _method.invokeMethod<Map>('consumePendingDiversion');
    if (res == null) return null;
    return res.map((k, v) => MapEntry(k.toString(), v.toString()));
  }

  Future<List<String>> getBlocklist() async {
    if (!_isAndroid) return [];
    final res = await _method.invokeMethod<List>('getBlocklist');
    return res?.map((e) => e.toString()).toList() ?? [];
  }

  Future<List<String>> setBlocklist(List<String> domains) async {
    if (!_isAndroid) return domains;
    final res = await _method.invokeMethod<List>('setBlocklist', {
      'domains': domains,
    });
    return res?.map((e) => e.toString()).toList() ?? domains;
  }

  Future<String> getMessage() async {
    if (!_isAndroid) {
      return 'Stay focused. This website is blocked by SiteGuard.';
    }
    return await _method.invokeMethod<String>('getMessage') ?? '';
  }

  Future<String> setMessage(String message) async {
    if (!_isAndroid) return message;
    return await _method.invokeMethod<String>('setMessage', {
          'message': message,
        }) ??
        message;
  }

  Future<bool> isServiceEnabled() async {
    if (!_isAndroid) return false;
    return await _method.invokeMethod<bool>('isServiceEnabled') ?? false;
  }

  Future<void> openAccessibilitySettings() async {
    if (!_isAndroid) return;
    await _method.invokeMethod('openAccessibilitySettings');
  }

  Future<void> openAppDetailsSettings() async {
    if (!_isAndroid) return;
    await _method.invokeMethod('openAppDetailsSettings');
  }

  Future<List<String>> isOperaInstalled() async {
    if (!_isAndroid) return [];
    final res = await _method.invokeMethod<List>('isOperaInstalled');
    return res?.map((e) => e.toString()).toList() ?? [];
  }

  Future<bool> isBatteryOptimizationIgnored() async {
    if (!_isAndroid) return true;
    return await _method.invokeMethod<bool>('isBatteryOptimizationIgnored') ??
        false;
  }

  Future<void> requestIgnoreBatteryOptimization() async {
    if (!_isAndroid) return;
    await _method.invokeMethod('requestIgnoreBatteryOptimization');
  }

  Future<bool> hasNotificationPermission() async {
    if (!_isAndroid) return true;
    return await _method.invokeMethod<bool>('hasNotificationPermission') ??
        false;
  }

  Future<bool> requestNotificationPermission() async {
    if (!_isAndroid) return true;
    return await _method.invokeMethod<bool>('requestNotificationPermission') ??
        false;
  }

  Future<bool> hasWriteSecureSettings() async {
    if (!_isAndroid) return false;
    return await _method.invokeMethod<bool>('hasWriteSecureSettings') ?? false;
  }

  Future<bool> getAdvancedAutoReenable() async {
    if (!_isAndroid) return false;
    return await _method.invokeMethod<bool>('getAdvancedAutoReenable') ?? false;
  }

  Future<void> setAdvancedAutoReenable(bool enabled) async {
    if (!_isAndroid) return;
    await _method.invokeMethod('setAdvancedAutoReenable', {'enabled': enabled});
  }

  Future<List<OffTimeGap>> getOffHistory() async {
    if (!_isAndroid) return [];
    final res = await _method.invokeMethod<List>('getOffHistory');
    if (res == null) return [];
    return res
        .whereType<Map>()
        .map((m) => OffTimeGap.fromMap(m))
        .toList();
  }

  Future<int> getBlocksToday() async {
    if (!_isAndroid) return 0;
    return await _method.invokeMethod<int>('getBlocksToday') ?? 0;
  }

  Future<OverlayExitAction> getOverlayAction() async {
    if (!_isAndroid) return OverlayExitAction.back;
    final raw = await _method.invokeMethod<String>('getOverlayAction');
    return OverlayExitAction.fromWire(raw);
  }

  Future<void> setOverlayAction(OverlayExitAction action) async {
    if (!_isAndroid) return;
    await _method.invokeMethod('setOverlayAction', {'action': action.wireValue});
  }

  Future<SiteGuardDiversionMode> getDiversionMode() async {
    if (!_isAndroid) return SiteGuardDiversionMode.overlayOnly;
    final raw = await _method.invokeMethod<String>('getDiversionMode');
    return SiteGuardDiversionMode.fromWire(raw);
  }

  Future<void> setDiversionMode(SiteGuardDiversionMode mode) async {
    if (!_isAndroid) return;
    await _method.invokeMethod('setDiversionMode', {'mode': mode.wireValue});
  }

  Future<List<String>> getUrlFieldIds() async {
    if (!_isAndroid) return [];
    final res = await _method.invokeMethod<List>('getUrlFieldIds');
    return res?.map((e) => e.toString()).toList() ?? [];
  }

  Future<List<String>> setUrlFieldIds(List<String> ids) async {
    if (!_isAndroid) return ids;
    final res = await _method.invokeMethod<List>('setUrlFieldIds', {'ids': ids});
    return res?.map((e) => e.toString()).toList() ?? ids;
  }

  Future<bool> isDnsVpnEnabled() async {
    if (!_isAndroid) return false;
    return await _method.invokeMethod<bool>('isDnsVpnEnabled') ?? false;
  }

  Future<bool> setDnsVpnEnabled(bool enabled) async {
    if (!_isAndroid) return false;
    return await _method.invokeMethod<bool>('setDnsVpnEnabled', {
          'enabled': enabled,
        }) ??
        false;
  }

  Future<String> getPackageName() async {
    if (!_isAndroid) return 'com.hasif.fdserver.fdserver';
    return await _method.invokeMethod<String>('getPackageName') ??
        'com.hasif.fdserver.fdserver';
  }

  Future<Map<String, String>> getCustomVideoConfig() async {
    if (!_isAndroid) return {'source': '', 'label': ''};
    final res = await _method.invokeMethod<Map>('getCustomVideoConfig');
    return {
      'source': (res?['source'] ?? '').toString(),
      'label': (res?['label'] ?? '').toString(),
    };
  }

  Future<void> setCustomVideoConfig({
    required String source,
    String label = '',
  }) async {
    if (!_isAndroid) return;
    await _method.invokeMethod('setCustomVideoConfig', {
      'source': source,
      'label': label,
    });
  }

  Future<bool> playCustomVideo({
    String reason = 'Focus Diversion',
    String? source,
    bool isPreview = false,
  }) async {
    if (!_isAndroid) return false;
    return await _method.invokeMethod<bool>('playCustomVideo', {
          'reason': reason,
          'source': ?source,
          'isPreview': isPreview,
        }) ??
        false;
  }

  Future<bool> isYoutubeAutoKillEnabled() async {
    if (!_isAndroid) return true;
    return await _method.invokeMethod<bool>('isYoutubeAutoKillEnabled') ?? true;
  }

  Future<void> setYoutubeAutoKillEnabled(bool enabled) async {
    if (!_isAndroid) return;
    await _method.invokeMethod('setYoutubeAutoKillEnabled', {
      'enabled': enabled,
    });
  }
}
